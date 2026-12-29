# Glossary

Plain-language explanations of the terms used in this repository.

**Sections:** [Core ideas](#core-ideas) · [Policy as Code](#policy-as-code) · [Kyverno](#kyverno) · [Kubernetes](#kubernetes) · [Cloud and access](#cloud-and-access) · [CI/CD and Git](#cicd-and-git) · [Compliance frameworks](#compliance-frameworks) · [Monitoring and response](#monitoring-and-response)

## Core ideas

| Term | Explanation |
|---|---|
| **Compliance** | Meeting the rules set by laws, standards, or your own organization, and being able to prove it. |
| **Configuration drift** | When a running system slowly stops matching its intended configuration, often because of manual changes. |
| **Declarative** | Describing the result you want ("3 copies running") and letting a tool work out the steps. |
| **DevOps** | A way of working where development and operations share responsibility for building, releasing, and running software. |
| **DevSecOps** | DevOps with security built into every stage instead of checked only at the end. |
| **Governance** | The rules and oversight that decide how systems may be used, and by whom. |
| **Hybrid cloud** | Using private infrastructure, such as your own data center, together with a public cloud. |
| **Infrastructure as Code (IaC)** | Defining servers, networks, and other infrastructure in files that can be reviewed, versioned, and applied automatically. |
| **Multi-cloud** | Using more than one cloud provider, such as AWS and Azure. |
| **Shift-left security** | Running security checks earlier in development, when problems are easier and cheaper to fix. |

## Policy as Code

| Term | Explanation |
|---|---|
| **Policy** | A rule that systems must follow, such as "containers must not run as root". |
| **Policy as Code (PaC)** | Writing policies as code so that tools can check and enforce them automatically. |
| **Policy engine** | A tool that compares a configuration with your policies and reports whether it is allowed. Kyverno and OPA are examples. |
| **Enforcement (soft and strict)** | Soft enforcement only warns about a violation. Strict enforcement blocks it. |
| **Policy violation** | A configuration that breaks a policy. |
| **False positive** | A check that flags something as a problem when it is actually fine. |
| **Open Policy Agent (OPA)** | A general-purpose policy engine that works with Kubernetes, Terraform, APIs, and more. |
| **Rego** | The language used to write OPA policies. |
| **`deny` rule** | A common naming convention in Rego: the rule returns a message for each violation, and nothing when all is well. |
| **Gatekeeper** | A tool that runs OPA policies inside a Kubernetes cluster as an admission controller. |
| **Terraform Sentinel** | HashiCorp's policy framework, used to check Terraform changes before they are applied. |

## Kyverno

| Term | Explanation |
|---|---|
| **Kyverno** | A policy engine made for Kubernetes, with policies written in YAML. |
| **`ValidatingPolicy`** | The Kyverno policy type that checks resources and accepts or rejects them. This repository's examples use it. |
| **`ClusterPolicy`** | Kyverno's older policy type. Kyverno v1.20 and later no longer run it. |
| **CEL (Common Expression Language)** | A small language for writing conditions. `ValidatingPolicy` uses it to express its checks. |
| **`Deny`** | The validation action that blocks a resource that breaks the policy. |
| **Background scan** | Checking resources that already exist in the cluster, not just new or changed ones. |
| **Policy report** | A Kubernetes resource (`policyreport`) that lists which resources passed or failed the policies. |
| **Kyverno CLI** | A command-line tool that tests files against policies without needing a cluster, which makes it useful in CI/CD. |

## Kubernetes

| Term | Explanation |
|---|---|
| **Kubernetes** | A platform that runs and manages containers across a group of machines. |
| **Cluster** | The group of machines that Kubernetes manages as one system. |
| **Container** | A lightweight, isolated package holding an application and what it needs to run. |
| **Container image** | The read-only template a container is started from, such as `nginx`. |
| **Signed image** | An image with a digital signature that proves who published it and that it has not been changed. |
| **Pod** | The smallest unit Kubernetes runs. It holds one or more containers. |
| **Deployment** | A resource that keeps a chosen number of identical Pods running and handles updates. |
| **Manifest** | A file, usually YAML, that describes a Kubernetes resource. |
| **Namespace** | A named section of a cluster used to separate resources. |
| **`kubectl`** | The command-line tool for working with a Kubernetes cluster. |
| **kind** | A tool that runs a Kubernetes cluster inside Docker, for practice and testing. |
| **API server** | The front door of a Kubernetes cluster. Every request goes through it. |
| **Admission controller** | A checkpoint that can accept, change, or reject a request before Kubernetes saves the resource. |
| **Init container** | A container that runs and finishes before the Pod's main containers start. |
| **Ephemeral container** | A temporary container added to a running Pod, usually for debugging. |
| **`securityContext`** | The settings that control a Pod's or container's privileges. |
| **Root** | The administrator user on Linux, with full permissions. Running containers as root increases the damage an attacker can do. |
| **`runAsNonRoot`** | A setting that makes Kubernetes refuse to start a container that would run as root. |
| **Privileged mode** | A setting that gives a container almost full access to its host machine. It should rarely be used. |
| **LoadBalancer** | A type of Kubernetes Service that makes an application reachable from outside the cluster, often from the internet. |

## Cloud and access

| Term | Explanation |
|---|---|
| **AWS, Azure, GCP** | The three largest public cloud providers: Amazon Web Services, Microsoft Azure, and Google Cloud Platform. |
| **IAM (Identity and Access Management)** | The system that controls who can do what in a cloud account. |
| **IAM role** | A set of permissions that a person or service can take on temporarily. |
| **Wildcard permission (`*`)** | A permission that matches everything. It is risky because it grants more access than needed. |
| **Least privilege** | Giving only the access a task needs, and nothing more. |
| **MFA (Multi-Factor Authentication)** | Requiring a second proof of identity, such as an app or security key, as well as a password. |
| **RBAC (Role-Based Access Control)** | Giving permissions to roles, then assigning people or services to those roles. |
| **SCP (Service Control Policy)** | An AWS rule that limits what accounts in an organization can do. It sets a maximum and does not grant access itself. |
| **S3 bucket** | A storage container for files in Amazon S3. |
| **Azure Blob Storage** | Microsoft Azure's file and object storage, similar to Amazon S3. |
| **Encrypted storage** | Storage where data is scrambled so that it can only be read with the right key. |
| **Tagging** | Adding labels to cloud resources, such as owner or environment, to track and manage them. |
| **CSPM (Cloud Security Posture Management)** | Tools that continuously check cloud accounts for risky settings. |
| **Secret management** | Safely storing and sharing passwords, keys, and tokens, and keeping them out of code. |
| **Terraform** | An IaC tool for creating and changing infrastructure across many providers. |
| **Ansible** | A tool that automates server configuration and software deployment. |

## CI/CD and Git

| Term | Explanation |
|---|---|
| **CI/CD** | Continuous Integration and Continuous Delivery or Deployment: automatically building, testing, and releasing code changes. |
| **Pipeline** | The series of automated steps a change goes through, such as build, test, and deploy. |
| **Git** | A version control system that records every change to a set of files. |
| **Pull Request (PR)** | A request to merge changes into a branch, giving others a chance to review them first. |
| **GitHub Actions** | GitHub's built-in service for running automated workflows. |
| **Workflow** | A GitHub Actions automation, defined by a YAML file in `.github/workflows/`. |
| **Required status check** | A check that must pass before GitHub allows a PR to be merged. |
| **Branch protection rules** | GitHub settings that restrict how a branch can be changed, for example by requiring checks or reviews. |
| **GitOps** | Using Git as the source of truth for what should be running, with a tool that keeps the live system in sync. |
| **SAST, DAST** | Static testing examines source code. Dynamic testing probes a running application. |
| **SCA (Software Composition Analysis)** | Checking third-party libraries for known vulnerabilities and license problems. |
| **SBOM (Software Bill of Materials)** | A list of the components inside a piece of software. |
| **Terraform plan** | A preview of what Terraform will create, change, or delete. |
| **Checkov** | A scanner that checks Terraform, Kubernetes, and other configuration files for unsafe settings. |
| **gitleaks** | A scanner that finds secrets in files and Git history. |
| **Semgrep** | A SAST tool that finds risky code patterns. |
| **Trivy** | A scanner that finds known vulnerabilities in images and dependencies, and unsafe settings in IaC. |
| **Cosign** | A tool that signs container images and verifies their signatures. |
| **Image digest** | A fingerprint of an image's exact content (`sha256:...`). Unlike a tag, it cannot be moved to another image. |
| **Keyless signing** | Signing with a short-lived certificate tied to an identity, instead of a long-lived private key. |
| **Transparency log** | A public, permanent record of signatures that anyone can check. |
| **ZAP** | A DAST tool that tests running web applications. |
| **Pinning** | Fixing a tool or dependency to an exact version or commit so that it cannot change unexpectedly. |
| **ArgoCD, FluxCD** | Two popular GitOps tools for Kubernetes. |
| **YAML** | A readable text format for configuration files, where indentation shows structure. |

## Compliance frameworks

| Term | Explanation |
|---|---|
| **NIST** | The US National Institute of Standards and Technology. It publishes widely used security guidance, such as the Cybersecurity Framework. |
| **ISO 27001** | An international standard for managing information security. Organizations can be certified against it. |
| **SOC 2** | An independent audit report on how well a service provider protects customer data. |
| **CIS Benchmarks** | Detailed secure-configuration guides for specific systems, such as Linux, Kubernetes, and AWS. |
| **GDPR** | The European Union's law on protecting personal data. |
| **HIPAA** | The US law that protects health information. |
| **Control** | A measure that reduces a risk, such as a policy, a process, or a technical setting. |
| **Compensating control** | A different measure used when the normal control cannot be applied. |
| **Evidence** | Records that prove a control exists and works. |
| **Exception** | An approved, time-limited decision not to meet a requirement. |
| **Finding** | A gap or weakness reported by an audit or a scan. |
| **Residual risk** | The risk that remains after controls are in place. |
| **Risk register** | A list of known risks with their ratings, owners, and treatment. |
| **Statement of Applicability** | The ISO 27001 document that lists which Annex A controls apply, and why. |

## Monitoring and response

| Term | Explanation |
|---|---|
| **Logging** | Recording what happens in a system so that it can be reviewed later. |
| **Monitoring** | Continuously measuring a system's health and behavior. |
| **Alerting** | Automatically notifying people when something needs attention. |
| **Auditing** | Reviewing records to confirm that rules were followed. |
| **Audit log** | A record of who did what, and when. |
| **Audit policy** | The Kubernetes file that decides which API requests are logged, and in how much detail. |
| **Threat detection** | Looking for signs of an attack or suspicious activity. |
| **Incident response** | The steps taken to contain, fix, and learn from a security incident. |
| **Vulnerability scanning** | Automatically checking systems or software for known security weaknesses. |
| **Prometheus** | A tool that collects and stores metrics, and can trigger alerts from them. |
| **Grafana** | A tool that displays metrics and logs in dashboards. |
