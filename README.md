# CF01 Capstone – Highly Available Web Page on AWS

**Author:** Suleiman Baba Mohammed · **Region:** eu-west-1 (Ireland) · **Built and torn down:** 2026-11-27

## Architecture

Browser → ALB (2 public subnets) → Auto Scaling group, 2 × t3.micro
(2 private subnets, 2 AZs, no public IPs) → S3 via Gateway endpoint, using an IAM role.
CloudWatch CPU alarm → SNS → email. No NAT Gateway.

### Planned network layout (illustrative)

These two images are the VPC creation wizard's preview of the planned layout. They are not the Resource map of the created VPC, which was not captured before teardown.

![VPC creation wizard preview, part 1](evidence/X1-vpc-wizard-preview.png)
![VPC creation wizard preview, part 2](evidence/X2-vpc-wizard-preview.png)

## Checklist evidence

| # | Checklist item | Evidence |
|---|---|---|
| 1 | Page via ALB DNS; no public IPs | [C1a](evidence/C1a-page-via-alb-dns.png), [C1b](evidence/C1b-instances-no-public-ip.png) |
| 2 | Two AZs; replacement after termination | [C2a](evidence/C2a-both-azs-serving.png), [C2b](evidence/C2b-instances-after-replacement.png) |
| 3 | Content from S3 via role, no keys | [C3a](evidence/C3a-instance-iam-role.png), [C3b](evidence/C3b-role-policy.png), [policy](config/s3-read-policy.json), [user data](config/user-data.sh) |
| 4 | Bucket private, versioning on | [C4a](evidence/C4a-bucket-block-public-access.png), [C4b](evidence/C4b-bucket-versioning.png) |
| 5 | App SG only from ALB SG on 80 | [C5](evidence/C5-app-sg-inbound-edit.png) |
| 6 | CPU alarm with SNS, tested | [C6a](evidence/C6a-alarm-details.png), [C6b](evidence/C6b-alarm-in-alarm-state.png), [C6c](evidence/C6c-sns-email.png) |

### Known gaps in the evidence

Everything was torn down before these gaps were found, so they can't be re-captured without rebuilding.

- **Item 2:** C2b shows one terminated instance and one running replacement in each AZ. The Auto Scaling group's Activity tab was not captured, so the replacement event itself is not shown.
- **Item 5:** C5 was taken on the Edit inbound rules page before saving. No screenshot shows the ALB's security group ID, so C5 alone doesn't prove that the source security group belongs to the ALB. Both security groups were deleted at teardown.
- **Item 6:** C6a shows the alarm's Details tab. The SNS action is proven by the email in C6c, not by C6a.

## Config files

- **Bucket name.** Both files use `cf01-suleiman-2026`, the bucket from this build (also visible in C4a and C4b). It was deleted at teardown. To reuse them, replace the name in `BUCKET` on line 7 of [`user-data.sh`](config/user-data.sh) and in the `Resource` ARN of [`s3-read-policy.json`](config/s3-read-policy.json).
- **User data changed after the build.** The build ran the starter user data, with the target group health check on `/`. The version here adds the Reliability fix from the review: it writes `/health.html` only when the S3 copy succeeds, logs errors to `/var/log/cf01-userdata.log`, and falls back safely if the instance metadata calls fail. To use it, set the target group health check path to `/health.html`.
- **Logs stay on the instance.** `/var/log/cf01-userdata.log` and `/var/log/cf01-web.log` are lost when an instance is terminated. The Operational Excellence finding below covers shipping them to CloudWatch Logs.
- **Redaction.** The AWS account ID has been removed from every screenshot.

## Known risks

The [Well-Architected review](well-architected-review.md) records three risks in this build:

| Pillar | Risk | Status |
|---|---|---|
| Reliability | The `/` health check passes even when the S3 read fails, so broken instances stay in service. | Fixed in `config/user-data.sh`; not tested in a rebuild. |
| Security | The ALB is internet-facing and open on port 80 to `0.0.0.0/0`, although the brief asks for an internal page. | Open: needs an internal ALB and a VPN. |
| Operational Excellence | No shell access (no public IP, no NAT, no Session Manager) and logs are lost on termination. | Open: needs SSM and CloudWatch Logs interface endpoints. |

## Teardown

[T1](evidence/T1-ec2-instances-terminated.png) · [T2](evidence/T2-load-balancers-empty.png) · [T3](evidence/T3-s3-bucket-deleted.png)
