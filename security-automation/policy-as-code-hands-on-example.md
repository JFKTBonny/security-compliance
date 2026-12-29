# Real-World Hands-on Example: Implementing Policy as Code Using Kyverno

This guide will walk you through a Kyverno Policy as Code (PaC) workflow. We'll cover:

✅ Writing a Kyverno policy.

✅ Enforcing it in a Kubernetes CI/CD pipeline.

✅ Automating policy checks before merging code.

✅ Notifying developers on policy violations.

---

## 1. Workflow Overview

This example enforces a security policy that ensures no Kubernetes Pod runs as root.

🔹 Security Team defines policies using Kyverno.

🔹 DevOps Engineer raises a Pull Request (PR) with a Kubernetes deployment.

🔹 CI/CD pipeline runs Kyverno to check policies.

🔹 If the policy check fails, the PR is blocked, and the developer is notified.

🔹 If the policy check passes, the PR is merged and deployed to Kubernetes.

---

## 2. Setup Kyverno in Kubernetes

First, install Kyverno in your Kubernetes cluster.

```bash
kubectl create -f https://github.com/kyverno/kyverno/releases/latest/download/install.yaml
```

Verify Kyverno is running:

```bash
kubectl get pods -n kyverno
```

---

## 3. Define a Kyverno Policy
   
This policy prevents Pods from running as root by enforcing a runAsNonRoot rule.

Create a YAML file (disallow-root-pods.yaml):

```yaml
apiVersion: policies.kyverno.io/v1
kind: ValidatingPolicy
metadata:
  name: disallow-root-pods
spec:
  validationActions:
  - Deny  # Blocks deployment if policy fails
  evaluation:
    background:
      enabled: true
  matchConstraints:
    resourceRules:
    - apiGroups: [""]
      apiVersions: ["v1"]
      operations: ["CREATE", "UPDATE"]
      resources: ["pods"]
  variables:
  - name: allContainers
    expression: >-
      object.spec.containers +
      object.spec.?initContainers.orValue([]) +
      object.spec.?ephemeralContainers.orValue([])
  validations:
  - message: "Running as root is not allowed. Set runAsNonRoot: true"
    expression: "object.spec.?securityContext.?runAsNonRoot.orValue(false) == true"
  - message: "Containers must not override runAsNonRoot with false"
    expression: >-
      variables.allContainers.all(c,
      c.?securityContext.?runAsNonRoot.orValue(true) == true)
```

The second rule stops a single container from overriding the Pod's setting. A tested copy is in [`kyverno/policies`](kyverno/policies/disallow-root-pods.yaml).

This uses the `ValidatingPolicy` type. Kyverno v1.20 and later no longer run the older `ClusterPolicy` type.

Apply the policy:

```bash
kubectl apply -f disallow-root-pods.yaml
```

Check if the policy is active:

```bash
kubectl get validatingpolicies.policies.kyverno.io
```

---

## 4. Create a Faulty Kubernetes Deployment

Create a deployment YAML file that violates the policy (nginx-root.yaml):

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-root
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      securityContext:
        runAsNonRoot: false  # 🚨 This violates the Kyverno policy 🚨
      containers:
      - name: nginx
        image: nginx
```

Try to apply it:

```bash
kubectl apply -f nginx-root.yaml
```
🚨 **Kyverno will block this deployment**

Check the violation logs:

```bash
kubectl get events --sort-by='.lastTimestamp'
```

---

## 5. Automate Policy Checks in CI/CD Pipeline

We'll integrate Kyverno policy checks into a GitHub Actions CI/CD pipeline.

**GitHub Actions Workflow**

Create .github/workflows/policy-check.yml:

```yaml
name: Kyverno Policy Check

on:
  pull_request:
    branches:
      - main

jobs:
  policy-check:
    runs-on: ubuntu-latest
    steps:
    - name: Checkout Repository
      uses: actions/checkout@v7

    - name: Install Kyverno CLI
      uses: kyverno/action-install-cli@v0.2.0
      with:
        release: 'v1.20.0'

    - name: Validate Kubernetes Manifests
      run: |
        kyverno apply policies/ --resource kubernetes-manifests/
```

📌 **How This Works:**

- Runs when a Pull Request (PR) is raised.

- Checks Kubernetes manifests against Kyverno policies.
  
- If policy violations are found, the check fails. Make `policy-check` a required status check in the branch protection rules to block the PR.

Store the policy in `policies/` and the Kubernetes manifests in `kubernetes-manifests/`.

---

## 6. Developer Workflow with Policy Enforcement

✅ **Case 1: Policy Passed**

**DevOps Engineer raises a PR** with a corrected manifest:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-secure
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      securityContext:
        runAsNonRoot: true  # ✅ This follows the Kyverno policy
      containers:
      - name: nginx
        image: nginxinc/nginx-unprivileged  # Runs as a non-root user
```

1. **CI/CD pipeline runs Kyverno checks.**
  
2. **Policy check passes** ✅.
   
3. **PR gets approved and merged into main.**
  
4. **Deployment proceeds to Kubernetes.**
   
🚨 **Case 2: Policy Failed**

1. **DevOps Engineer raises a PR** with a policy-violating manifest (runAsNonRoot: false).

2. **CI/CD pipeline runs Kyverno checks.**
   
3. **Kyverno detects the violation** and blocks the PR ❌.

4. **Engineer is notified** via GitHub Actions.
   
5. **Fix is required before merging.**

---

## 7. Monitor and Audit Policy Violations

Kyverno logs all policy violations.

Check violations:
```bash
kubectl get policyreport -A
```

Get details of failed policy enforcement:

```bash
kubectl describe policyreport -n default
```

🔹 **Use Grafana or Prometheus** to monitor policy violations in real-time.

---

## 8. Summary

✅ **Kyverno prevents non-compliant Kubernetes deployments.**

✅ **Policy checks run automatically in CI/CD pipelines.**

✅ **PRs are blocked if security rules are violated.**

✅ **Developers are notified when policies fail.**

✅ **Policies are stored as code for version control and auditing.**

This approach automates security enforcement in DevOps workflows while ensuring infrastructure compliance.

---

## 9. Next Steps
   
🚀 Extend policies for network security, RBAC, and compliance.

🔍 Integrate with monitoring tools to track violations.

🔄 Use GitOps (ArgoCD/FluxCD) for policy-driven deployments.
