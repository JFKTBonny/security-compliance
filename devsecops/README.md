# DevSecOps

Build security into each stage of delivery, so problems are found while they are still easy to fix.

- [Tools](tools.md): what each tool does and how to choose
- [Labs](labs.md): try gitleaks, Semgrep, Checkov, Trivy, and Cosign

## Security by stage

| Stage | Check | Finds | Tools |
|---|---|---|---|
| Commit | Secret scanning | Passwords, keys, and tokens | **gitleaks** |
| Pull request | Static analysis (SAST) | Risky code | Semgrep, CodeQL |
| Pull request | IaC scanning | Unsafe Terraform, Kubernetes, and pipeline settings | **Checkov**, Trivy |
| Pull request | Policy as Code | Changes that break your own rules | **OPA**, **Kyverno** |
| Build | Dependency scanning (SCA) and SBOM | Known vulnerabilities in libraries | Trivy, Grype, Syft, OSV-Scanner |
| Package | Image scanning and signing | Vulnerable or altered images | Trivy, Grype, Cosign |
| Deploy | Admission control | Unsafe resources entering the cluster | Kyverno, Gatekeeper |
| Running | Dynamic testing (DAST) | Problems visible only in a live system | ZAP |

Tools in **bold** run in this repository's pipeline. It has no application or image of its own to build, so the others are covered in the labs and the tools guide.

## This repository's pipeline

[`.github/workflows/policy-check.yml`](../.github/workflows/policy-check.yml) runs on every pull request to `main` and on every push to it. Each job can also be run locally:

| Job | Tool | Local command |
|---|---|---|
| `kyverno` | Kyverno CLI | `make test-kyverno` |
| `terraform` | OPA | `make test-terraform` |
| `checkov` | Checkov | `make checkov` |
| `secrets` | gitleaks | `make secrets` (current files only; the pipeline scans the full history) |
| `links` | [`check_links.py`](../scripts/check_links.py) | `make links` |

It also shows some practices worth copying:

- **Minimal permissions:** the workflow token can only read the repository.
- **Pinned actions:** each action uses a full commit hash, because tags can be moved to different code.
- **Verified downloads:** the secret scanner's checksum is checked before it runs.
- **No stored credentials:** `persist-credentials: false` keeps the token out of the Git configuration.

Failed checks block merging only when they are required. In GitHub, add a branch protection rule or ruleset for `main` that requires `kyverno`, `terraform`, `checkov`, `secrets`, and `links`, plus at least one review.

## If a secret is exposed

1. **Revoke or rotate it first.** Assume it has been copied.
2. Check the logs for use of the secret.
3. Move the new one to a secret manager.
4. Remove it from the code, and from history if needed. This does not replace step 1.
5. Record what happened using the [incident response plan](../threat-detection/incident-response-plan.md).

## Introduce checks gradually

1. Run a new check in warning mode and measure the results.
2. Fix or formally accept existing findings.
3. Block new serious findings.
4. Tighten the threshold over time, and remove checks that produce only noise.
