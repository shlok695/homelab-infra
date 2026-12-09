#!/bin/bash
# Runs inside LocalStack on every start (ready.d). LocalStack keeps no data on our
# license, so recreate the Terraform state bucket; fail loudly if we can't.
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
EP=http://127.0.0.1:4566   # an IP, not "localhost": keeps the AWS CLI on path-style S3 URLs
if aws --endpoint-url="$EP" s3api head-bucket --bucket tf-state 2>/dev/null; then
  echo "ready.d: tf-state already present"
elif aws --endpoint-url="$EP" s3 mb s3://tf-state; then
  echo "ready.d: tf-state created"
else
  echo "ready.d: FAILED to create tf-state" >&2
  exit 1
fi
