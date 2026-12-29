# Compliance Basics

Compliance means meeting a set of requirements **and being able to prove it**. Security reduces risk; compliance shows others that you do so consistently. You need both: a secure system with no records fails an audit, and a well-documented system can still be insecure.

## The chain

Everything in compliance follows this chain:

**Requirement → Risk → Control → Evidence → Audit**

| Step | Question | Example |
|---|---|---|
| Requirement | What must we do? | Limit access according to need |
| Risk | What could go wrong? | A compromised container takes over its host |
| Control | What do we do about it? | Block privileged containers |
| Evidence | How do we prove it? | Policy file, test results, policy reports |
| Audit | Does an assessor agree? | The auditor tests a sample |

## 1. Set the scope

List the systems, data, people, and vendors the requirements cover. A smaller, well-justified scope is easier to protect and audit. Leaving out something that handles in-scope data is a serious error.

## 2. Assess risk

1. Identify what you need to protect and what could go wrong.
2. Rate **likelihood** and **impact** from 1 (low) to 5 (high).
3. Multiply them for a score from 1 to 25.
4. Choose a treatment and an owner.
5. Rate the risk again with the controls in place. What remains is the **residual risk**.

| Treatment | Meaning |
|---|---|
| Mitigate | Add controls to reduce the risk |
| Avoid | Stop the activity that causes it |
| Transfer | Share the cost, for example through insurance |
| Accept | Take no further action, with approval from someone who has the authority |

Record the results in the [risk register](templates/risk-register.csv).

## 3. Choose controls

| Type | Purpose | Example |
|---|---|---|
| Preventive | Stop a problem | Admission policy that rejects root containers |
| Detective | Notice a problem | Alert on a new administrator |
| Corrective | Fix a problem | Restore from backup |

Controls can be technical (a policy), administrative (a training program), or physical (a locked server room). Automated enforcement covers only part of the first group.

A good control has an owner, a clear description, a frequency, and a way to test it:

> The platform team blocks privileged containers in all production clusters through an admission policy. The policy is tested on every pull request, and policy reports are reviewed monthly.

## 4. Collect evidence

Good evidence shows **what** was checked, **when**, **by whom or what**, and **on which system**.

| Strong | Weak |
|---|---|
| Exported report with a timestamp and source | Undated screenshot |
| Ticket showing request, approval, and completion | "We always do that" |
| Records covering the whole period | One example from last week |

Collect evidence as work happens instead of just before the audit, store it where it cannot be quietly changed, and keep secrets and personal data out of it. Track it in the [evidence log](templates/evidence-log.csv).

## 5. Handle exceptions

Sometimes a system cannot meet a requirement. A documented exception is manageable; an undocumented one is a finding. Record these in the [exception register](templates/exception-register.csv):

- The requirement and the affected system
- The reason and the risk
- A **compensating control** that reduces the risk another way
- An approver other than the requester
- An expiry date

## 6. Go through an audit

1. **Readiness review:** compare current practice with the requirements and fix the gaps.
2. **Evidence request:** the auditor lists what they need.
3. **Testing:** they interview people, inspect settings, and sample records.
4. **Findings:** gaps are reported, and you respond with a fix, an owner, and a date.
5. **Report or certificate**, followed by ongoing monitoring.

Auditors test two separate things:

- **Design:** would this control work if followed?
- **Operating effectiveness:** did it actually work throughout the period?

## Exercise: run a mock audit

1. Choose a small project you own and write its scope in one paragraph.
2. Add five risks to the risk register.
3. Pick five controls from the [control mapping](control-mapping.md).
4. Collect one piece of evidence for each.
5. Ask someone else to test the evidence, or return to it a week later and challenge it yourself.
6. Write up each gap with a fix, an owner, and a date.

You have finished when another person can confirm each control works using only your evidence.
