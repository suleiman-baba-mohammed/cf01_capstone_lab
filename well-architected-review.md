# CF01 Capstone – Well-Architected Review

**Author:** Suleiman Baba Mohammed · **Region:** eu-west-1 (Ireland) · **Date:** 27/11/2026

The build meets the brief: two AZs behind an ALB, content from S3 through an instance role, and a CPU alarm to SNS. Three risks remain, found while building and testing it in eu-west-1.

## Findings

| Pillar | Risk you found | Remediation | Trade-off |
| --- | --- | --- | --- |
| Reliability | The target group health check requests `/`, which returns HTTP 200 even when the instance failed to read `index.html` from S3. During the build, both instances served the "Could not read index.html from S3" fallback page and the ALB still marked them healthy, so users got a broken page and Auto Scaling never replaced anything. | Change the user data to write a `health.html` file only after `aws s3 cp` succeeds, and set the target group health check path to `/health.html`. Instances that cannot read the content then fail the check and the Auto Scaling group (with ELB health checks on) replaces them. | If the bucket or role is misconfigured, every instance fails the check and the page goes fully down instead of showing a degraded message. The user data also gets slightly more complex. |
| Security | The brief asks for an internal page, but the ALB is internet-facing and its security group accepts port 80 from `0.0.0.0/0`. Anyone who finds the DNS name can read the page. | Recreate the ALB with the Internal scheme and reach it over AWS Client VPN or Site-to-Site VPN, with the ALB security group allowing only the VPN's CIDR range. | Client VPN adds an hourly charge per subnet association plus a charge per active connection, and every user needs a VPN client installed and configured. |
| Operational Excellence | There is no way to look inside an instance. It has no public IP and no NAT, so SSH and Session Manager are unavailable, and logs such as `/var/log/cf01-web.log` and the cloud-init output stay on the instance and are lost when it is terminated. Troubleshooting the S3 error relied only on the console's system log. | Add interface VPC endpoints for `ssm`, `ssmmessages` and `ec2messages`, attach `AmazonSSMManagedInstanceCore` to the instance role, and use Session Manager for shell access. Send logs to CloudWatch Logs with the CloudWatch agent through a `logs` interface endpoint. | Four interface endpoints across two AZs cost about $64 a month before data processing (8 × $0.011 an hour in eu-west-1), roughly double the ~$35 a month for the two t3.micro instances and the ALB. The role also gains permissions beyond read-only S3. |
