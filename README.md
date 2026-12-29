# Security & Compliance for DevOps and Cloud

Welcome to the **Security & Compliance** repository. This repository is dedicated to providing security best practices, compliance guidelines, automation scripts, and tools for **DevOps and Cloud Engineers**.

## What This Repository Covers

   - **[Cloud Security](cloud-security/)**: Security best practices for AWS, Azure, and GCP.

   - **[DevSecOps](devsecops/)**: Integrating security into CI/CD pipelines.

   - **[Infrastructure as Code (IaC) Security](iac-security/)**: Securing Terraform, Ansible, and Kubernetes configurations.

   - **[Compliance Frameworks](compliance-frameworks/)**: NIST, ISO 27001, SOC 2, CIS Benchmarks, GDPR, HIPAA.

   - **[Security Automation](security-automation/)**: Scripts for vulnerability scanning, secret management, and policy enforcement.

   - **[Threat Detection & Incident Response](threat-detection/)**: Logging, monitoring, and alerting strategies.

## Repository Structure

```text
security-compliance
├── cloud-security/           # Cloud account baseline and checks
├── devsecops/                # Security in CI/CD pipelines
├── iac-security/             # Terraform, Ansible, and Kubernetes practices, with a Terraform lab
├── compliance-frameworks/    # Compliance basics, frameworks, control mapping, and templates
├── security-automation/      # Policy as Code guides and Kyverno policies
├── threat-detection/         # Logging, alerts, and incident response
├── docs/                     # Glossary, and setup and publishing guide
├── scripts/                  # Documentation link checker
├── .github/workflows/        # Automated checks
├── Makefile                  # Runs the same checks locally
└── README.md                 # Repository overview
```

## Learning Path

| Step | Study | You are done when you can |
|---|---|---|
| 1 | [Compliance basics](compliance-frameworks/compliance-basics.md) | Explain requirement, risk, control, and evidence using your own example |
| 2 | [Frameworks overview](compliance-frameworks/frameworks-overview.md) | Say which frameworks apply to a given company, and why |
| 3 | [Cloud security](cloud-security/README.md) | Check an account against the baseline |
| 4 | [Policy as Code](security-automation/policy-as-code.md) and its [hands-on example](security-automation/policy-as-code-hands-on-example.md) | Write a policy with a passing and a failing test |
| 5 | [IaC security](iac-security/README.md) | Block an unsafe Terraform plan |
| 6 | [DevSecOps](devsecops/README.md), its [tools](devsecops/tools.md), and [labs](devsecops/labs.md) | Add a required security check to a pipeline |
| 7 | [Threat detection](threat-detection/README.md) and its [audit lab](threat-detection/audit-lab.md) | Find an intruder's actions in an audit log, run the incident exercise and record the gaps |
| 8 | [CIS Benchmarks lab](compliance-frameworks/cis-benchmarks.md) | Justify fixing or accepting a failed check |
| 9 | [Control mapping](compliance-frameworks/control-mapping.md) | Link one control to several frameworks |
| 10 | [Mock audit](compliance-frameworks/compliance-basics.md#exercise-run-a-mock-audit) | Prove five controls using only your evidence |

## Run the Checks

Install the [Kyverno CLI](https://kyverno.io/docs/kyverno-cli/) (1.20 or later), [OPA](https://www.openpolicyagent.org/docs/#running-opa) (1.0 or later), [Checkov](https://github.com/bridgecrewio/checkov), and [gitleaks](https://github.com/gitleaks/gitleaks) (8.19 or later), then run:

```bash
make -j4 test
```

GitHub Actions runs these checks on pull requests to `main`. To install the tools and publish your own copy, follow the [setup and publishing guide](docs/publishing-guide.md).

## Getting Started

1. **Clone the repository**:

```bash
     git clone https://github.com/JFKTBonny/security-compliance.git
   
     cd security-compliance
```
   
2. **Follow the [learning path](#learning-path)**, or go straight to the section you need.

3. **Look up unfamiliar terms** in the [Glossary](docs/glossary.md).
   
## Contributing

Contributions are welcome. If you have security automation scripts, best practices, or compliance guides to share, feel free to open an issue or submit a pull request.

## License

This repository follows the **MIT License**. Feel free to use and contribute.
