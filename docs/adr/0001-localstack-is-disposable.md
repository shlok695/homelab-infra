# 0001. LocalStack is disposable; rebuild from Terraform on start

- Status: Accepted
- Date: 2026-12-08

## Context
Our LocalStack license (freemium) does not persist data across restarts, even with
PERSISTENCE=1 and SNAPSHOT_SAVE_STRATEGY=SCHEDULED. A restart on 2026-12-07 wiped every
bucket, queue and schedule, including the Terraform state bucket.

## Decision
Treat LocalStack as disposable. A ready.d init script recreates the `tf-state` bucket on
every start, and `terraform apply` from envs/local rebuilds all resources.

## Alternatives considered
- Paid plan with persistence: costs money for a homelab.
- Local Terraform backend on disk: state would survive but describe resources that no
  longer exist after a restart.

## Consequences
- After any LocalStack restart: `docker compose up -d`, then `terraform apply`.
- Anything stored only in LocalStack is lost on restart: queued messages (acceptable,
  the next schedule re-sends) and S3 objects. IPL backups must also be copied to
  /home/shlok/backups on the HDD.
- The Tailscale IP remains in early commits; it is only reachable inside the tailnet,
  so history is not rewritten.
