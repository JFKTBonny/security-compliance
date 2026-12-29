# Lab: Test the Audit Policy on a Local Cluster

Start a local Kubernetes cluster that uses [`audit-policy.yaml`](audit-policy.yaml), act like an intruder, then find the traces in the audit log.

**You need:** Docker, [kind](https://kind.sigs.k8s.io/), `kubectl`, and `jq`. Run every step in the same terminal, starting from the repository root.

## How it fits together

```text
kubectl ──request──> API server ──first matching rule──> audit.log
                         │
                         └── reads audit-policy.yaml
```

Every request to the cluster goes through the API server. For each one, it goes down the policy and applies the **first** rule that matches. That rule's level decides how much is recorded:

| Level | Records |
|---|---|
| `None` | Nothing |
| `Metadata` | Who, what, when, and the result |
| `Request` | Metadata and the request body |
| `RequestResponse` | Metadata, the request body, and the response body |

## 1. Create the cluster

[`kind-audit-cluster.yaml`](kind-audit-cluster.yaml) mounts the policy into the cluster and sets the API server's audit options. The first line keeps your normal Kubernetes configuration untouched.

```bash
export KUBECONFIG="$(mktemp)"
kind create cluster --name audit-lab --config threat-detection/kind-audit-cluster.yaml --wait 90s
```

Confirm that the API server is using the policy:

```bash
kubectl -n kube-system get pod -l component=kube-apiserver -o yaml | grep -- '- --audit'
```

If the cluster does not start, the usual causes are a mistake in the policy file or running the command from another folder.

## 2. Generate activity

**Create and read a Secret:**

```bash
kubectl create secret generic db-password --from-literal=password=SuperSecret123
kubectl get secret db-password -o yaml > /dev/null
```

**Try to read it as a user without permission.** This is meant to fail with `Forbidden`:

```bash
kubectl get secret db-password --as=mallory
```

**Run a command inside a container:**

```bash
kubectl run web --image=nginxinc/nginx-unprivileged:stable
kubectl wait --for=condition=Ready pod/web --timeout=120s
kubectl exec web -- cat /etc/passwd > /dev/null
```

**Give someone full control of the cluster:**

```bash
kubectl create clusterrolebinding backdoor --clusterrole=cluster-admin --user=mallory
```

**Make a request that the policy ignores:**

```bash
kubectl get --raw /version > /dev/null
```

## 3. Read the audit log

Copy the log out of the cluster. Each line is one event in JSON:

```bash
LOG="$(mktemp)"
docker exec audit-lab-control-plane cat /var/log/kubernetes/audit.log > "$LOG"
wc -l < "$LOG"
```

**Who touched the Secret?**

```bash
jq -r 'select(.stage == "ResponseComplete" and .objectRef.resource == "secrets" and .objectRef.name == "db-password")
  | [.level, .verb, (.impersonatedUser.username // .user.username), .responseStatus.code] | @tsv' "$LOG"
```

```text
Metadata  create  kubernetes-admin  201
Metadata  get     kubernetes-admin  200
Metadata  get     mallory           403
```

The `403` is the blocked attempt. Repeated ones are worth an alert.

**Who ran commands in a container?**

```bash
jq -r 'select(.stage == "ResponseComplete" and .objectRef.subresource == "exec")
  | [.level, .user.username, .objectRef.namespace, .objectRef.name, .requestURI] | @tsv' "$LOG"
```

```text
Metadata  kubernetes-admin  default  web  /api/v1/namespaces/default/pods/web/exec?command=cat&command=%2Fetc%2Fpasswd&...
```

The command appears in the address, but its output is not recorded. Commands typed inside an interactive shell are not recorded either; you need a runtime security tool for that.

**Who received full control of the cluster?**

```bash
jq -r 'select(.stage == "ResponseComplete" and .verb == "create" and .objectRef.resource == "clusterrolebindings"
    and .requestObject.roleRef.name == "cluster-admin" and .objectRef.name == "backdoor")
  | [.level, .user.username, .requestObject.metadata.name, .requestObject.subjects[0].name] | @tsv' "$LOG"
```

```text
RequestResponse  kubernetes-admin  backdoor  mallory
```

This event includes the full request, so you can see exactly what was granted and to whom.

## 4. Test the policy

Good evidence shows that a control does what it claims. Check two things that must **not** be in the log.

**The Secret's value**, as plain text or in the base64 form Kubernetes uses:

```bash
grep -c -e 'SuperSecret123' -e "$(printf 'SuperSecret123' | base64)" "$LOG"
```

**Requests to `/version`**, which the policy skips:

```bash
jq -r 'select(.requestURI == "/version") | .auditID' "$LOG" | wc -l
```

**Expected result:** both print `0`.

| Activity | Rule in the policy | Level | Result |
|---|---|---|---|
| Create, read, or fail to read a Secret | Secrets and tokens | `Metadata` | Recorded without the value |
| Run a command in a container | Interactive access | `Metadata` | Recorded with the command |
| Grant `cluster-admin` | Permission changes | `RequestResponse` | Recorded in full |
| Request `/version` | High-volume reads | `None` | Not recorded |

## 5. Clean up

```bash
kind delete cluster --name audit-lab
rm -f "$LOG" "$KUBECONFIG"
unset LOG KUBECONFIG
```

## Exercise: see why rule order and levels matter

1. In `audit-policy.yaml`, change the level of the first rule from `Metadata` to `RequestResponse`.
2. Repeat steps 1 to 4. The Secret test no longer prints `0`: the password is now stored in the log.
3. Change it back, delete the cluster, and test again.

Then write an alert for the `backdoor` event: its severity, its owner, and the first step. Use the [incident response plan](incident-response-plan.md) to decide what happens next.
