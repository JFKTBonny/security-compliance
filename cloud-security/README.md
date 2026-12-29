# Cloud Security

A baseline for AWS, Azure, and GCP accounts.

## Shared responsibility

The provider secures the cloud itself: buildings, hardware, and the services it runs. You secure what you put in it: identities, data, network rules, and configuration. The line moves with the service, so you manage more on a virtual machine than on a managed database.

## Baseline checklist

| Area | Do this | AWS | Azure | GCP |
|---|---|---|---|---|
| Administrator accounts | Protect with MFA and avoid daily use | Root user | Global Administrator | Super Admin |
| People | Use single sign-on, not separate cloud users | IAM Identity Center | Microsoft Entra ID | Cloud Identity |
| Workloads | Use temporary credentials, not long-lived keys | IAM roles | Managed identities | Attached service accounts |
| Guardrails | Set limits above individual accounts | SCPs | Azure Policy | Organization Policy |
| Audit logs | Turn on everywhere and store separately | CloudTrail | Activity Log | Cloud Audit Logs |
| Storage | Block public access by default | S3 Block Public Access | Disable anonymous blob access | Public access prevention |
| Encryption keys | Control access and rotation | KMS | Key Vault | Cloud KMS |
| Threat detection | Turn on and send alerts to someone | GuardDuty | Defender for Cloud | Security Command Center |

## Check an AWS account

These commands only read settings. Run them with a read-only role.

```bash
# Is MFA enabled on the root user? 1 means yes.
aws iam get-account-summary --query 'SummaryMap.AccountMFAEnabled'

# Does the root user have access keys? 0 is the goal.
aws iam get-account-summary --query 'SummaryMap.AccountAccessKeysPresent'

# Is public S3 access blocked for the whole account? All four should be true.
aws s3control get-public-access-block \
  --account-id "$(aws sts get-caller-identity --query Account --output text)"

# Is there a trail that covers every region?
aws cloudtrail describe-trails --query 'trailList[].{Name:Name,MultiRegion:IsMultiRegionTrail}'

# Which security group rules are open to the internet?
aws ec2 describe-security-group-rules \
  --query "SecurityGroupRules[?CidrIpv4=='0.0.0.0/0' && !IsEgress].[GroupId,IpProtocol,FromPort,ToPort]" \
  --output table
```

The last command covers one region and IPv4 only, so repeat it for each region you use and for `CidrIpv6=='::/0'`.

## Least privilege in practice

1. Start with no access and add only what a task needs.
2. Avoid `*` in actions and resources.
3. Separate production from development with different accounts, subscriptions, or projects.
4. Review unused permissions regularly and remove them.
5. Make high-privilege access temporary and logged.

## Next

- Enforce these rules before deployment with [IaC security](../iac-security/README.md).
- Connect them to requirements with the [control mapping](../compliance-frameworks/control-mapping.md).
