#!/bin/bash
# CF01 capstone starter user data - Amazon Linux 2023
# Change ONE line: the name of your S3 bucket.
BUCKET="cf01-suleiman-2026"

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
REGION=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/region)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)

mkdir -p /srv/www
aws s3 cp "s3://$BUCKET/index.html" /srv/www/index.html --region "$REGION" \
  || echo "<h1>Could not read index.html from S3 - check the role and the endpoint</h1>" > /srv/www/index.html
echo "<p>Served from $AZ</p>" >> /srv/www/index.html

cd /srv/www && nohup python3 -m http.server 80 > /var/log/cf01-web.log 2>&1 &
