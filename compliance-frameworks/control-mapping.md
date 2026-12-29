# Control Mapping

One technical control often supports several frameworks. Mapping them lets you implement and test once, then reuse the evidence.

The references are common, reasonable matches, not official equivalents. A control usually meets **part** of a requirement, so confirm the mapping with your assessor.

## Controls implemented in this repository

| ID | Control | How it is checked | Evidence | NIST 800-53 | ISO 27001:2022 | SOC 2 |
|---|---|---|---|---|---|---|
| C-01 | Containers do not run as root | [`disallow-root-pods`](../security-automation/kyverno/policies/disallow-root-pods.yaml) | Kyverno test results, policy reports | AC-6, CM-6 | A.8.2, A.8.9 | CC6.1, CC6.3 |
| C-02 | Privileged containers are blocked | [`disallow-privileged-containers`](../security-automation/kyverno/policies/disallow-privileged-containers.yaml) | Kyverno test results, policy reports | AC-6, CM-7 | A.8.2, A.8.9 | CC6.1, CC6.3 |
| C-03 | S3 buckets block public access | [Terraform policy](../iac-security/terraform/policy/terraform.rego), [Checkov](../devsecops/checkov-required.yaml) | Policy output for each plan, Checkov results | AC-3, SC-7 | A.5.15, A.8.9 | CC6.1, CC6.6 |
| C-04 | SSH and RDP are closed to the internet | [Terraform policy](../iac-security/terraform/policy/terraform.rego), [Checkov](../devsecops/checkov-required.yaml) | Policy output for each plan, Checkov results | SC-7, CM-7 | A.8.20, A.8.22 | CC6.6 |
| C-05 | S3 buckets have an owner and environment | [Terraform policy](../iac-security/terraform/policy/terraform.rego) | Policy output for each plan | CM-8 | A.5.9 | CC6.1 |
| C-06 | Secrets are kept out of Git | [CI workflow](../.github/workflows/policy-check.yml) | Secret scan results | IA-5 | A.5.17, A.8.4 | CC6.1 |
| C-07 | Changes are tested before merging | [CI workflow](../.github/workflows/policy-check.yml) and branch protection | Pull request history, check results | CM-3 | A.8.32 | CC8.1 |
| C-08 | Cluster activity is logged | [Audit policy](../threat-detection/audit-policy.yaml), tested in the [audit lab](../threat-detection/audit-lab.md) | Audit logs, retention settings | AU-2, AU-12 | A.8.15 | CC7.2 |

C-07 also needs branch protection, and C-08 needs the audit policy installed on a cluster. Files alone do not make a control operate.

## Controls to add in your own environment

| Control | Evidence | NIST 800-53 | ISO 27001:2022 | SOC 2 |
|---|---|---|---|---|
| Multi-factor authentication for all users | Identity provider settings, user export | IA-2 | A.8.5 | CC6.1 |
| Regular access reviews | Signed-off review, removal tickets | AC-2 | A.5.18 | CC6.2, CC6.3 |
| Encryption at rest | Configuration export | SC-28 | A.8.24 | CC6.1 |
| Encryption in transit | TLS scan results | SC-8 | A.8.24 | CC6.7 |
| Vulnerabilities fixed within set times | Scan reports, closed tickets | RA-5, SI-2 | A.8.8 | CC7.1 |
| Alerts reviewed and escalated | Alert history, tickets | AU-6, SI-4 | A.8.16 | CC7.2, CC7.3 |
| Incident response plan tested | Exercise notes, follow-up actions | IR-3, IR-8 | A.5.24, A.5.26 | CC7.4 |
| Backups restored successfully | Restore test record | CP-4, CP-9 | A.8.13 | A1.2, A1.3 |

In the SOC 2 column, `A1.x` is the Availability category, which applies only if it is in your report's scope.

## GDPR and HIPAA

These laws describe outcomes rather than specific settings. The controls above can support GDPR Article 32 (security of processing) and the HIPAA technical safeguards in 45 CFR 164.312, such as access control, audit controls, and transmission security. They do not cover the legal duties, such as lawful basis, individual rights, or contracts.

## Add a control

1. Start from a risk in your [risk register](templates/risk-register.csv).
2. Write the control as a statement someone can test.
3. Automate the check where possible, with one passing and one failing test.
4. Decide what evidence it produces and where that is kept.
5. Map it to the exact text of each framework you follow.
