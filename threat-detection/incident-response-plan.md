# Incident Response Plan

**Template.** Replace the text in `[brackets]`, get it approved, and test it at least once a year.

| | |
|---|---|
| Owner | [role] |
| Approved by and date | [name, date] |
| Last tested | [date] |

## Roles

| Role | Responsibility | Primary | Backup |
|---|---|---|---|
| Incident lead | Makes decisions and coordinates | [name] | [name] |
| Technical lead | Investigates and fixes | [name] | [name] |
| Communications | Updates staff, customers, and partners | [name] | [name] |
| Legal and privacy | Decides on notification duties | [name] | [name] |

Keep this list, with phone numbers, somewhere you can reach if your main systems are down.

## Severity

| Level | Meaning | Response target |
|---|---|---|
| Critical | Confirmed breach of sensitive data, or a major outage | [time] |
| High | Likely compromise of an important system | [time] |
| Medium | Limited impact, contained | [time] |
| Low | Suspicious activity with no known impact | [time] |

## Steps

### 1. Confirm and record

- Open an incident record and note the time you became aware. Legal deadlines may depend on it.
- Set the severity and assign an incident lead.
- Use a communication channel the attacker is unlikely to have access to.

### 2. Contain

- Preserve logs, snapshots, and other evidence before changing or deleting anything, unless waiting would cause more harm.
- Isolate affected systems.
- Revoke exposed credentials and active sessions.

### 3. Remove and recover

- Find and fix the cause, not only the symptoms.
- Rebuild from a trusted source, and restore clean backups.
- Watch closely for signs of return.

### 4. Notify

Involve legal and privacy early. They decide who must be told and when. Examples to check:

- **GDPR:** the authority within 72 hours of becoming aware, where feasible, unless a risk to individuals is unlikely
- **HIPAA:** affected individuals without unreasonable delay, and within 60 days of discovery at the latest
- **Contracts:** customer agreements may set shorter deadlines

### 5. Learn

Hold a blameless review within [number] days. Record the timeline, the cause, what worked, what did not, and follow-up actions with owners and dates.

## Incident record

| Time (UTC) | Event or action | Person | Evidence |
|---|---|---|---|
| | | | |

## Practice exercise

> A developer reports that a cloud access key was pushed to a public repository two hours ago.

Talk through it as a team in 30 minutes. Who leads? What is revoked first? Which logs show whether it was used? Who must be told? Record the gaps as follow-up actions.
