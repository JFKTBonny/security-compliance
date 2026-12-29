# Threat Detection & Incident Response

Record what happens, notice what matters, and respond in a planned way.

- [Kubernetes audit policy](audit-policy.yaml)
- [Audit lab](audit-lab.md): test the policy on a local cluster
- [Incident response plan template](incident-response-plan.md)

## What to log

| Source | Look for |
|---|---|
| Identity provider | Repeated failed sign-ins, MFA changes, new administrators |
| Cloud audit logs | Logging turned off, new access keys, policy changes, use of the root account |
| Kubernetes audit logs | `exec` into Pods, Secret access, RBAC changes |
| Applications | Failed authorization, unusual data exports |
| Network | Connections to unexpected destinations |

Send logs to separate storage that the monitored system's administrators cannot change. Synchronize clocks, keep secrets and personal data out of logs, and set retention according to your legal and contractual requirements.

## Useful alerts

Each alert should have an owner, a severity, and a written first step. If nobody would act on it, make it a report instead.

| Alert | First step |
|---|---|
| Audit logging is disabled | Turn it back on, then find out who disabled it |
| A cluster-admin binding is created | Confirm there is an approved change |
| Someone runs `exec` in a production Pod | Contact the user and check for a ticket |
| Policy violations rise suddenly | Check recent deployments and policy changes |

## Kubernetes audit logging

The [audit policy](audit-policy.yaml) records who accessed Secrets without storing their contents, and keeps full detail for RBAC and Kyverno policy changes.

**Try it first:** the [audit lab](audit-lab.md) runs the policy on a local kind cluster, simulates suspicious activity, and tests what was recorded.

**On a real cluster** where you manage the control plane, use the same API server options as [`kind-audit-cluster.yaml`](kind-audit-cluster.yaml), and mount both paths into the API server Pod. A mistake can stop the API server from starting, so test the change on another cluster first. Also send the log to separate storage, because the file on the node can be lost or altered.

Managed services such as EKS, AKS, and GKE have their own audit log settings instead.
