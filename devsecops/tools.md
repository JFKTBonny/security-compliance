# DevSecOps Tools

What each tool does and when to choose it. All of these are free to use locally; check each project's license before using it commercially.

**Used here** means the tool runs in this repository's [pipeline](README.md#this-repositorys-pipeline). **Lab** links to an exercise.

## Secrets

| Tool | What it does | Try it |
|---|---|---|
| [gitleaks](https://github.com/gitleaks/gitleaks) | Finds passwords, keys, and tokens in files and Git history | Used here, [lab](labs.md#1-find-secrets-with-gitleaks) |

## Your own code (SAST)

| Tool | What it does | Try it |
|---|---|---|
| [Semgrep](https://github.com/semgrep/semgrep) | Finds risky code patterns in many languages, with rules you can write yourself | [Lab](labs.md#2-scan-code-with-semgrep) |
| [CodeQL](https://codeql.github.com/) | Follows how data moves through code. Built into GitHub, and free for public repositories | |

## Infrastructure as Code

| Tool | What it does | Try it |
|---|---|---|
| [Checkov](https://github.com/bridgecrewio/checkov) | Scans Terraform, Kubernetes, GitHub Actions, and more against a large set of ready-made checks | Used here, [lab](labs.md#3-scan-infrastructure-with-checkov) |
| [Trivy](https://github.com/aquasecurity/trivy) | Also scans IaC, using `trivy config` | [Lab](labs.md#4-scan-an-image-with-trivy) covers images |
| [OPA](https://www.openpolicyagent.org/) | Checks your own rules, written in Rego | Used here, [lab](../iac-security/README.md#lab-check-a-terraform-plan) |
| [Kyverno](https://kyverno.io/) | Checks Kubernetes resources before merging and in the cluster | Used here, [lab](../security-automation/README.md#lab-run-the-kyverno-policies) |

Two older scanners still appear in many tutorials. Terrascan is archived, and tfsec's maintainers moved its development into Trivy. Avoid both in new projects.

## Dependencies and images

| Tool | What it does | Try it |
|---|---|---|
| [Trivy](https://github.com/aquasecurity/trivy) | Finds known vulnerabilities in images, files, and SBOMs | [Lab](labs.md#4-scan-an-image-with-trivy) |
| [Grype](https://github.com/anchore/grype) | Finds known vulnerabilities in images and SBOMs. An alternative to Trivy | |
| [Syft](https://github.com/anchore/syft) | Creates SBOMs. Works well with Grype | |
| [OSV-Scanner](https://github.com/google/osv-scanner) | Checks dependency lock files against the OSV database | |
| [Hadolint](https://github.com/hadolint/hadolint) | Checks Dockerfiles for mistakes | |
| [Cosign](https://github.com/sigstore/cosign) | Signs images and verifies signatures | Labs: [sign](labs.md#5-sign-an-image-with-cosign), [verify](labs.md#6-verify-a-public-image-with-cosign) |

## Running applications (DAST)

| Tool | What it does | Try it |
|---|---|---|
| [ZAP](https://github.com/zaproxy/zaproxy) | Tests a running web application for weaknesses. Use it only on systems you have permission to test | |

## Checkov, Trivy, OPA, or Kyverno?

They overlap, but answer different questions:

| Question | Use |
|---|---|
| Does this code follow well-known good practice? | Checkov or Trivy. One is usually enough |
| Does this Terraform plan follow **our** rules? | OPA |
| Should this resource be allowed into the cluster? | Kyverno or Gatekeeper |

A scanner reads code before deployment. Only an admission controller can stop someone who bypasses the pipeline, so a mature setup uses both.

## Choosing a tool

1. Start with the risk, not the tool.
2. Prefer one tool that people act on over three they ignore.
3. Check that it is actively maintained.
4. Test it on your own code, and count the false positives.
5. Confirm that it returns an error code, so it can stop a pipeline.

## Protect the tools themselves

Security tools run with access to your code and often to credentials, which makes them a target. In March 2026, attackers published a [malicious Trivy release and moved existing GitHub Action tags](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23) to code that stole credentials.

- Pin actions to a full commit hash, not a tag.
- Pin tool versions, and verify checksums or signatures.
- Give scanning jobs read-only permissions and no deployment credentials.
- Read the release notes before updating.
