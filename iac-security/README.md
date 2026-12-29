# Infrastructure as Code (IaC) Security

Find unsafe infrastructure settings before they are deployed.

## Good practices

| Tool | Practice |
|---|---|
| Terraform | Keep state in encrypted remote storage with locking and restricted access. State can contain secrets. |
| Terraform | Pin provider versions and commit `.terraform.lock.hcl`. |
| Terraform | Review the plan, then apply that exact saved plan. |
| Ansible | Encrypt secrets with Ansible Vault or read them from a secret manager. |
| Ansible | Use `become` only for tasks that need it, and `no_log: true` for tasks that handle secrets. |
| Kubernetes | Run as non-root, drop unneeded capabilities, and set resource limits. |
| Kubernetes | Give each workload its own service account with minimal RBAC permissions. |
| All | Never store secrets in code. Review every change through a pull request. |

## Lab: check a Terraform plan

The policy in [`terraform/policy/terraform.rego`](terraform/policy/terraform.rego) rejects a plan when:

- an S3 bucket has no public access block, or any of its four settings is off
- an S3 bucket has no `Owner` or `Environment` tag
- a security group rule opens port 22 or 3389 to the internet

**You need:** [Terraform](https://developer.hashicorp.com/terraform/install) and [OPA](https://www.openpolicyagent.org/docs/#running-opa). No AWS account is needed, and nothing is deployed.

### 1. Test the policy

From the repository root:

```bash
opa test iac-security/terraform/policy -v
```

### 2. Check the non-compliant example

```bash
cd iac-security/terraform/examples/non-compliant

# Placeholder values. The example never contacts AWS.
export AWS_ACCESS_KEY_ID=example AWS_SECRET_ACCESS_KEY=example

terraform init
terraform plan -out=tfplan
terraform show -json tfplan > plan.json
opa eval --fail-defined --format pretty \
  --data ../../policy/terraform.rego --input plan.json 'data.main.deny[msg]'
```

OPA lists four violations and exits with an error, which would fail a pipeline.

### 3. Check the compliant example

Repeat step 2 in `examples/compliant`. OPA prints `undefined`, meaning no violations, and exits successfully.

Plan files can contain sensitive values. This repository's `.gitignore` keeps them out of Git.

### Limits

The policy reads only the root module, and only separate `aws_vpc_security_group_ingress_rule` resources. It does not check child modules, or rules written inside `aws_security_group`. Use an IaC scanner alongside it for wider coverage, as in the [Checkov lab](../devsecops/labs.md#3-scan-infrastructure-with-checkov).

## Exercise

Add a rule that requires S3 bucket versioning. Write one passing and one failing test in [`terraform_test.rego`](terraform/policy/terraform_test.rego), then add it to the [control mapping](../compliance-frameworks/control-mapping.md).
