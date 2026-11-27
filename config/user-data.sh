#!/bin/bash
# CF01 capstone user data - Amazon Linux 2023
# BUCKET is the bucket used in this build (deleted at teardown).
# To reuse the script, set BUCKET to your own bucket name.
# Set the target group health check path to /health.html, so an
# instance that could not read index.html from S3 is marked unhealthy.
BUCKET="cf01-suleiman-2026"
LOG=/var/log/cf01-userdata.log

log() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }

TOKEN=$(curl -sf --max-time 5 -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300") || log "ERROR: could not get an IMDSv2 token"
imds() { curl -sf --max-time 5 -H "X-aws-ec2-metadata-token: $TOKEN" "http://169.254.169.254/latest/meta-data/$1"; }

REGION=$(imds placement/region) || { log "ERROR: could not read the Region, using eu-west-1"; REGION="eu-west-1"; }
AZ=$(imds placement/availability-zone) || { log "ERROR: could not read the AZ"; AZ="an unknown AZ"; }

mkdir -p /srv/www
if aws s3 cp "s3://$BUCKET/index.html" /srv/www/index.html --region "$REGION" \
     --cli-connect-timeout 10 --cli-read-timeout 20 >>"$LOG" 2>&1; then
  echo "ok" > /srv/www/health.html
  log "Copied index.html from s3://$BUCKET"
else
  log "ERROR: could not read s3://$BUCKET/index.html - check the bucket name, the instance role and the S3 gateway endpoint route"
  echo "<h1>Could not read index.html from S3 - check the role and the endpoint</h1>" > /srv/www/index.html
fi
echo "<p>Served from $AZ</p>" >> /srv/www/index.html

cd /srv/www && nohup python3 -m http.server 80 >> /var/log/cf01-web.log 2>&1 &
