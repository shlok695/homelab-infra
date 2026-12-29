#!/usr/bin/env bash
# Rebuild LocalStack resources from Terraform after svps boots (ADR 0001:
# LocalStack keeps no data across restarts, so everything comes back from code).
set -euo pipefail
REPO=/home/shlok/homelab-infra
ENV_DIR="$REPO/envs/local"
log() { echo "[localstack-apply] $*"; }

# 1. Only ever apply what is merged on main, with no local edits.
branch=$(git -C "$REPO" rev-parse --abbrev-ref HEAD)
if [[ "$branch" != "main" ]] || ! git -C "$REPO" diff --quiet; then
  log "repo is not on a clean main (branch=$branch); refusing to apply"
  exit 1
fi

# 2. Wait up to 10 minutes for LocalStack to report healthy.
healthy() { [[ "$(docker inspect -f '{{.State.Health.Status}}' localstack 2>/dev/null)" == healthy ]]; }
for _ in $(seq 1 120); do healthy && break; sleep 5; done
healthy || { log "LocalStack not healthy after 10 minutes"; exit 1; }

# 3. Wait up to 2 minutes for the ready.d script to recreate the state bucket.
for _ in $(seq 1 24); do
  aws --profile localstack s3api head-bucket --bucket tf-state 2>/dev/null && break
  sleep 5
done

# 4. Rebuild. With an empty LocalStack this adds everything; otherwise it changes nothing.
cd "$ENV_DIR"
terraform init -backend-config=backend.hcl -reconfigure -input=false
terraform apply -auto-approve -input=false
log "done"
