# Setup and Publishing Guide

Take this repository from a local folder to a checked project on GitHub. Follow the parts in order, from the repository root.

- [ ] [1. Install the tools](#1-install-the-tools)
- [ ] [2. Run the checks locally](#2-run-the-checks-locally)
- [ ] [3. Prepare the repository](#3-prepare-the-repository)
- [ ] [4. Push to a private GitHub repository](#4-push-to-a-private-github-repository)
- [ ] [5. Confirm that every job passes](#5-confirm-that-every-job-passes)
- [ ] [6. Add a license](#6-add-a-license)
- [ ] [7. Make it public and protect `main`](#7-make-it-public-and-protect-main)

## 1. Install the tools

These commands are for 64-bit Intel or AMD Linux, and use the same versions as the [pipeline](../.github/workflows/policy-check.yml). Each download is checked against its published checksum.

You also need `git`, `make`, `curl`, `python3`, [pipx](https://pipx.pypa.io/), and the [GitHub CLI](https://cli.github.com/).

```bash
mkdir -p ~/.local/bin
TMP="$(mktemp -d)"

# gitleaks
curl -fsSL -o "$TMP/gitleaks_8.30.1_linux_x64.tar.gz" https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz
curl -fsSL -o "$TMP/gitleaks.txt" https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_checksums.txt
(cd "$TMP" && sha256sum --check --ignore-missing gitleaks.txt) && tar -xzf "$TMP/gitleaks_8.30.1_linux_x64.tar.gz" -C ~/.local/bin gitleaks

# Kyverno CLI
curl -fsSL -o "$TMP/kyverno-cli_v1.20.0_linux_x86_64.tar.gz" https://github.com/kyverno/kyverno/releases/download/v1.20.0/kyverno-cli_v1.20.0_linux_x86_64.tar.gz
curl -fsSL -o "$TMP/kyverno.txt" https://github.com/kyverno/kyverno/releases/download/v1.20.0/checksums.txt
(cd "$TMP" && sha256sum --check --ignore-missing kyverno.txt) && tar -xzf "$TMP/kyverno-cli_v1.20.0_linux_x86_64.tar.gz" -C ~/.local/bin kyverno

# OPA
curl -fsSL -o "$TMP/opa_linux_amd64_static" https://github.com/open-policy-agent/opa/releases/download/v1.23.3/opa_linux_amd64_static
curl -fsSL -o "$TMP/opa.txt" https://github.com/open-policy-agent/opa/releases/download/v1.23.3/opa_linux_amd64_static.sha256
(cd "$TMP" && sha256sum --check opa.txt) && install -m 755 "$TMP/opa_linux_amd64_static" ~/.local/bin/opa

# Checkov
pipx install checkov==3.4.20

rm -r "$TMP"
```

Open a new terminal, then confirm that your shell finds the new versions:

```bash
command -v gitleaks kyverno opa checkov
gitleaks version
```

If `gitleaks` still points to `/usr/bin/gitleaks`, an older system version is being used. Put `~/.local/bin` first in your `PATH`:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
```

## 2. Run the checks locally

```bash
make -j4 test
```

**Expected result:** the command finishes without an error. The [labs](../devsecops/labs.md) need a few more tools, but publishing does not.

## 3. Prepare the repository

**Replace the placeholder** in the README with your GitHub username:

```bash
gh auth login
GH_USER="$(gh api user --jq .login)"
sed -i "s/your-username/$GH_USER/" README.md
grep 'git clone' README.md
```

**Choose the email shown in your commits.** Everyone can see it once the repository is public. To keep yours private, copy your `noreply` address from [GitHub email settings](https://github.com/settings/emails) and use it for this repository after `git init` below:

```bash
git init -b main
git config user.email "YOUR-NOREPLY-ADDRESS"
```

**Review what will be published, then commit it:**

```bash
git add .
git status --short
git commit -m "Add security and compliance learning repository"
```

Look for anything private in the list: real risk registers, evidence, audit logs, or keys. Then scan the commit for secrets:

```bash
gitleaks git --redact .
```

## 4. Push to a private GitHub repository

Start private, so you can fix problems before anyone sees them:

```bash
gh repo create security-compliance --private --source=. --remote=origin --push
```

If GitHub rejects the workflow file, your login lacks one permission. Add it and push again:

```bash
gh auth refresh -s workflow
git push -u origin main
```

## 5. Confirm that every job passes

The push starts the pipeline. Follow it from the terminal:

```bash
gh run list --workflow policy-check.yml
gh run watch --exit-status
```

**Expected result:** `kyverno`, `terraform`, `checkov`, `secrets`, and `links` all pass.

If a job fails, read its log:

```bash
gh run view --log-failed
```

| Problem | What to do |
|---|---|
| A download timed out | Run it again with `gh run rerun --failed` |
| A check failed | Run the matching [`make` command](../devsecops/README.md#this-repositorys-pipeline), fix the cause, commit, and push |
| `secrets` found a real secret | **Revoke it first**, then follow [If a secret is exposed](../devsecops/README.md#if-a-secret-is-exposed) |
| No run appears | Check that the branch is `main` and that Actions is enabled in the repository settings |

**Test that the pipeline can also fail.** On a branch, break a link in any Markdown file and open a pull request. The `links` job should fail. Close the pull request afterward.

## 6. Add a license

Do this once every job passes, and before making the repository public. Without a license, others can read your work but have no clear permission to reuse it.

The README already says MIT, which lets anyone reuse the content, including commercially, as long as they keep your copyright notice. If you prefer another license, compare them at [choosealicense.com](https://choosealicense.com/) and update the README.

```bash
gh api licenses/mit --jq .body > LICENSE
```

Open `LICENSE`, replace `[year]` and `[fullname]`, then publish it:

```bash
git add LICENSE
git commit -m "Add MIT license"
git push
```

## 7. Make it public and protect `main`

Making a repository public exposes its **whole history**, not only the current files. When you are ready, open **Settings → General → Danger Zone → Change visibility**.

Then require the checks, so that a failing change cannot be merged:

1. Open **Settings → Rules → Rulesets** and create a branch ruleset.
2. Set it to **Active** and target the default branch.
3. Turn on **Require a pull request before merging**. If you work alone, set required approvals to 0, because you cannot approve your own pull request.
4. Turn on **Require status checks to pass**, and add `kyverno`, `terraform`, `checkov`, `secrets`, and `links`.
5. Turn on **Block force pushes**.

On GitHub's free plan, rulesets are enforced only on public repositories.

Finally, open **Settings → Advanced Security** and turn on secret scanning with push protection and Dependabot alerts, where available.

## Keep it healthy

- Update pinned versions regularly: the workflow, this guide, and the labs should match.
- Send every change through a pull request.
- Review the [control mapping](../compliance-frameworks/control-mapping.md) when a control changes.
