# Security Automation

Scripts for vulnerability scanning, secret management, and policy enforcement.

- [Policy as Code](policy-as-code.md): concepts, tools, and best practices
- [Policy as Code: Hands-on Example](policy-as-code-hands-on-example.md): enforcing policies with Kyverno

## Lab: run the Kyverno policies

| File | Purpose |
|---|---|
| [`disallow-root-pods.yaml`](kyverno/policies/disallow-root-pods.yaml) | Requires Pods to run as a non-root user |
| [`disallow-privileged-containers.yaml`](kyverno/policies/disallow-privileged-containers.yaml) | Blocks privileged containers |
| [`resources.yaml`](kyverno/tests/resources.yaml) | Good and bad examples |
| [`kyverno-test.yaml`](kyverno/tests/kyverno-test.yaml) | The expected result for each example |

Install the [Kyverno CLI](https://kyverno.io/docs/kyverno-cli/), version 1.20 or later, then run this from the repository root. No cluster is needed.

```bash
make test-kyverno
```

To enforce the policies on a test cluster that already runs Kyverno:

```bash
kubectl apply -f security-automation/kyverno/policies/
```

They reject non-compliant Pods in most namespaces. On a shared cluster, change `Deny` to `Audit` first and review the policy reports before blocking anything.

## Related

- Secret scanning: [DevSecOps](../devsecops/README.md)
- Terraform policies: [IaC security](../iac-security/README.md)
