# Frameworks Overview

| Framework | Type | Applies to | Result |
|---|---|---|---|
| [NIST CSF and SP 800-53](#nist) | Guidance and control catalog | Voluntary for most; SP 800-53 is required for US federal systems | Self-assessment, or authorization for federal systems |
| [ISO/IEC 27001](#isoiec-27001) | International standard | Any organization that chooses it | Certificate |
| [SOC 2](#soc-2) | Attestation | Service providers, usually at customers' request | Auditor's report |
| [CIS Benchmarks](#cis-benchmarks) | Configuration guides | Anyone running the covered technology | Benchmark score |
| [GDPR](#gdpr) | EU law | Organizations handling personal data of people in the EU, in many cases even from outside it | Legal obligation |
| [HIPAA](#hipaa) | US law | Health plans, most health care providers, clearinghouses, and their business associates | Legal obligation |

## NIST

**Cybersecurity Framework (CSF) 2.0** organizes security outcomes into six functions: Govern, Identify, Protect, Detect, Respond, and Recover. It is a good way to structure a program or explain it to leadership.

**SP 800-53 Revision 5** is a detailed catalog of controls grouped into families, such as AC (Access Control), AU (Audit and Accountability), CM (Configuration Management), and IR (Incident Response).

## ISO/IEC 27001

Sets requirements for an information security management system (ISMS): a repeatable process for managing security risk. The 2022 edition has two parts to know:

- **Clauses 4–10** are mandatory. They cover context, leadership, planning, support, operation, evaluation, and improvement.
- **Annex A** lists 93 reference controls. You decide which apply based on risk and justify the choice in a **Statement of Applicability**.

An accredited body audits in two stages. Certificates normally last three years, with surveillance audits in between.

## SOC 2

An independent accountant reports on controls against the Trust Services Criteria: **Security** (always included), Availability, Processing Integrity, Confidentiality, and Privacy.

- **Type 1** covers whether controls are suitably designed at a point in time.
- **Type 2** also covers whether they operated effectively over a period, often 3 to 12 months.

SOC 2 is a report with an auditor's opinion, not a certification.

## CIS Benchmarks

Specific settings for operating systems, cloud platforms, Kubernetes, and more. **Level 1** is a practical baseline. **Level 2** is stricter and may affect functionality. Try one in the [CIS Benchmarks lab](cis-benchmarks.md).

These differ from the **CIS Controls**, which are a prioritized list of security practices.

## GDPR

Key articles for engineers:

| Article | Topic |
|---|---|
| 5 | Principles, including data minimization, storage limitation, and accountability |
| 6 | Lawful basis for processing |
| 15–22 | Individual rights, such as access and erasure |
| 25 | Data protection by design and by default |
| 28 | Contracts with processors |
| 30 | Records of processing activities |
| 32 | Security of processing |
| 33–34 | Breach notification: to the authority within 72 hours of becoming aware, where feasible, unless a risk to individuals is unlikely |

## HIPAA

- **Privacy Rule:** how protected health information (PHI) may be used and shared.
- **Security Rule:** administrative, physical, and technical safeguards for electronic PHI (45 CFR 164.308, 164.310, and 164.312).
- **Breach Notification Rule:** affected individuals must be told without unreasonable delay, and within 60 days of discovery at the latest.

A vendor that handles PHI for a covered organization normally needs a **business associate agreement**.

## Where to start

- **Learning:** CIS Benchmarks first, because you can test them, then NIST CSF for the wider picture.
- **Selling software to businesses:** SOC 2 or ISO 27001, depending on what customers ask for.
- **Handling personal or health data:** find out which laws apply first, with legal advice.

## Official sources

- [NIST CSF](https://www.nist.gov/cyberframework) and [SP 800-53](https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final)
- [ISO/IEC 27001](https://www.iso.org/standard/27001)
- [AICPA SOC resources](https://www.aicpa-cima.com/topic/audit-assurance/audit-and-assurance-greater-than-soc-2)
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks)
- [GDPR text](https://eur-lex.europa.eu/eli/reg/2016/679/oj)
- [HIPAA Security Rule](https://www.hhs.gov/hipaa/for-professionals/security/index.html)
