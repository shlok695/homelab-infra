#! /bin/bash
# Runs inside the localstack container every time it finishes starting.
# Localstack keeps no data across restarts on our license, so we need to re-create the terraform state bucket every time. 'Terraform apply' then rebuolds everything else.
set -euo pipefail
export AWS_Access_Key_ID=test AWS_Secret_Access_Key=test AWS_DEFAULT_REGION=us-east-1
aws --endpoint-url=http://localhost:4566 s3 mb s3://tf-state 2>/dev/null || true
echo "ready.d: tf-state bucket created"
