.PHONY: test test-kyverno test-terraform checkov secrets links

# Run everything. Use `make -j4 test` to run the checks at the same time.
test: test-kyverno test-terraform checkov secrets links

test-kyverno:
	kyverno test security-automation/kyverno/tests --require-tests

test-terraform:
	opa check --strict iac-security/terraform/policy
	opa test iac-security/terraform/policy

checkov:
	checkov --config-file devsecops/checkov-required.yaml -d iac-security/terraform/examples/compliant
	checkov --config-file devsecops/checkov-required.yaml -d .github

secrets:
	gitleaks dir --redact .

links:
	python3 scripts/check_links.py
