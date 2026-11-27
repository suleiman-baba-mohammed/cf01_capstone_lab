# CF01 Capstone – Highly Available Web Page on AWS

**Author:** Suleiman Baba Mohammed · **Region:** eu-west-1 (Ireland) · **Built and torn down:** 27/11/2026

## Architecture

Browser → ALB (2 public subnets) → Auto Scaling group, 2 × t3.micro
(2 private subnets, 2 AZs, no public IPs) → S3 via Gateway endpoint, using an IAM role.
CloudWatch CPU alarm → SNS → email. No NAT Gateway.

The two images below are the VPC creation wizard's preview of the planned layout, not the Resource map of the created VPC.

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
- **Item 5:** C5 was taken on the Edit inbound rules page before saving. No screenshot shows the ALB's security group ID, so C5 alone doesn't prove that `sg-066535e3dab9f26e1` belongs to the ALB.
- **Item 6:** C6a shows the alarm's Details tab. The SNS action is proven by the email in C6c, not by C6a.

### Notes on the config files

- `config/user-data.sh` and `config/s3-read-policy.json` contain the bucket name used in the build, `cf01-suleiman-2026`, which is also visible in C4a and C4b. The bucket has been deleted.
- The AWS account ID has been removed from every screenshot.

## Teardown

[T1](evidence/T1-ec2-instances-terminated.png) · [T2](evidence/T2-load-balancers-empty.png) · [T3](evidence/T3-s3-bucket-deleted.png)

## Well-Architected review

See [well-architected-review.md](well-architected-review.md).
