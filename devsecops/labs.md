# DevSecOps Labs

Short exercises to run from the repository root. Each needs the tool named in its title and an internet connection; the signing lab also needs Docker. Nothing is deployed.

## 1. Find secrets with gitleaks

Install [gitleaks](https://github.com/gitleaks/gitleaks) 8.19 or later, then scan the current files:

```bash
make secrets
```

To scan the full history of a Git repository:

```bash
gitleaks git --redact .
```

**Expected result:** `no leaks found`.

## 2. Scan code with Semgrep

```bash
pipx install semgrep
semgrep scan --config p/python --config p/security-audit --metrics=off --error scripts
```

`--error` makes the command fail when it finds something.

**Expected result:** 0 findings.

## 3. Scan infrastructure with Checkov

```bash
pipx install checkov==3.4.20
```

**Scan the unsafe example** with every Terraform check:

```bash
checkov -d iac-security/terraform/examples/non-compliant --framework terraform --compact --quiet
```

Checkov fails 9 checks. Two are serious: SSH is open to the internet (`CKV_AWS_24`), and the bucket has no public access block (`CKV2_AWS_6`). Others, such as cross-region replication, depend on what the bucket is for.

**Scan the safe example:**

```bash
checkov -d iac-security/terraform/examples/compliant --framework terraform --compact --quiet
```

It still fails 7 checks. This is normal: a scanner does not know which recommendations matter to you, so a team has to decide.

**Apply that decision.** [`checkov-required.yaml`](checkov-required.yaml) lists only the checks that must block a change:

```bash
make checkov
```

**Expected result:** no failed checks.

To accept a finding on one resource, record the reason next to it:

```hcl
resource "aws_s3_bucket" "logs" {
  # checkov:skip=CKV_AWS_144:Temporary logs do not need replication
  bucket_prefix = "example-logs-"
}
```

Add it to the [exception register](../compliance-frameworks/templates/exception-register.csv) too, so that it has an approver and an expiry date.

**Exercise:** turn on bucket versioning in the safe example, add `CKV_AWS_21` to `checkov-required.yaml`, and make the scan pass.

## 4. Scan an image with Trivy

Install [Trivy](https://github.com/aquasecurity/trivy), then look for serious vulnerabilities that already have a fix:

```bash
trivy image --scanners vuln --pkg-types os --severity HIGH,CRITICAL \
  --ignore-unfixed --exit-code 1 nginxinc/nginx-unprivileged:stable
```

`--pkg-types os` checks only operating system packages, which avoids a large extra download. Leave it out to include application libraries.

**Expected result:** this changes over time. If anything is listed, a newer image or a rebuild is needed, and the command fails.

Next, create an SBOM and scan that instead of the image:

```bash
trivy image --pkg-types os --format cyclonedx --output sbom.json nginxinc/nginx-unprivileged:stable
trivy sbom --severity HIGH,CRITICAL sbom.json
```

Keep the SBOM with each release. When a new vulnerability is announced, you can check what you shipped without rebuilding it.

## 5. Sign an image with Cosign

A signature proves who published an image and that it has not changed since. In this lab you sign an image with your own key, verify it, then see what happens when someone replaces it.

Install [Cosign](https://github.com/sigstore/cosign) 3 or later and Docker. Everything stays on your computer, in a temporary registry.

**Start a local registry and push an image to it:**

```bash
docker run -d --rm --name sign-lab -p 127.0.0.1:5001:5000 registry:3

docker pull gcr.io/distroless/static-debian12:latest
docker tag gcr.io/distroless/static-debian12:latest localhost:5001/demo:1.0
docker push localhost:5001/demo:1.0
```

**Create a key pair** in a temporary folder outside the repository. Cosign asks for a password to protect the private key:

```bash
cd "$(mktemp -d)"
cosign generate-key-pair
```

`cosign.key` is private and signs images. `cosign.pub` is public and verifies them.

**Sign the image by its digest.** A tag such as `1.0` can be moved to another image, but a digest always means the same content:

```bash
DIGEST=$(docker inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' localhost:5001/demo:1.0 | grep '^localhost:5001/')
echo "$DIGEST"

cosign signing-config create > signing-config.json
cosign sign --key cosign.key --signing-config signing-config.json "$DIGEST"
```

The empty signing configuration keeps this practice signature out of Sigstore's public transparency log, where entries are permanent.

**Verify it with the public key:**

```bash
cosign verify --key cosign.pub --rekor-threshold=0 localhost:5001/demo:1.0
```

`--rekor-threshold=0` tells Cosign not to expect a transparency log entry, because you did not create one. Do not use it for images that should have one.

**Expected result:** the output says the signature was verified against the specified public key.

Cosign also prints a warning that the log check was skipped. Its summary may still mention the transparency log, but no entry was checked here.

**Now replace the image**, as an attacker with access to the registry could:

```bash
docker pull gcr.io/distroless/static-debian12:debug
docker tag gcr.io/distroless/static-debian12:debug localhost:5001/demo:1.0
docker push localhost:5001/demo:1.0

cosign verify --key cosign.pub --rekor-threshold=0 localhost:5001/demo:1.0
```

**Expected result:** verification fails. The tag is the same, but nobody signed this content.

**Clean up:**

```bash
docker stop sign-lab
docker rmi localhost:5001/demo:1.0 gcr.io/distroless/static-debian12:latest gcr.io/distroless/static-debian12:debug
rm cosign.key cosign.pub signing-config.json
cd -
```

### Signing in a real pipeline

A long-lived private key must be stored, protected, and rotated. There are two common ways to avoid keeping it in a file:

- **Keyless signing:** the pipeline proves its identity and receives a certificate that lasts a few minutes. In GitHub Actions, give the job `id-token: write` permission and run `cosign sign --yes "$DIGEST"`. This writes the identity, including the repository name, to a **public** log.
- **A key management service:** the key never leaves AWS KMS, Azure Key Vault, or Google Cloud KMS, for example `cosign sign --key awskms:///alias/image-signing "$DIGEST"`.

Sign only after the tests and scans pass. A signature shows where an image came from, not that it is safe.

## 6. Verify a public image with Cosign

The previous lab checked a signature with a key. Many public images use keyless signing instead, so you check the signer's **identity**:

```bash
cosign verify gcr.io/distroless/static-debian12 \
  --certificate-identity keyless@distroless.iam.gserviceaccount.com \
  --certificate-oidc-issuer https://accounts.google.com
```

**Expected result:** the output says the claims and the certificate were verified.

Change the identity and it fails, because a signature is useful only if you check **who** signed. To enforce this in a cluster, use an admission controller such as Kyverno to reject images without a valid signature.
