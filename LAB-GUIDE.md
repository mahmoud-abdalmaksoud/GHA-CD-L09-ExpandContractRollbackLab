# LAB-GUIDE — Lesson 09: Expand-Contract, Data-Safe Rollbacks & Emergency Fixes

## Step 0: Verify Local Baseline
```powershell
dotnet restore TicketFlow.sln
dotnet build TicketFlow.sln -c Release --no-restore
dotnet test TicketFlow.sln -c Release --no-build
```

## Step 1: Create Disposable Public GitHub Repo & Push Baseline
```powershell
git init -b main
git add .
git commit -m "chore: L09 starter baseline (v1.0.0 single CustomerName schema)"
gh repo create GHA-CD-L09-ExpandContractRollbackLab --public --source=. --remote=origin --push
```

## Step 2: Bootstrap SQL Server & Blue-Green Nginx on Staging & Production VPS
1. On **both** Staging VPS and Production VPS (Ubuntu, RAM >= 2 GB, Docker + Compose + Nginx):
   - Copy `deploy/docker-compose.db.yml` and `deploy/scripts/init-db-users.sql` to `/opt/ticketflow/db/`.
   - Start SQL Server (`docker compose -f docker-compose.db.yml up -d`) and verify `docker ps` shows `(healthy)`.
   - Run `init-db-users.sql` once via `sqlcmd` to create `TicketFlowDb`, `tf_migrator`, and `tf_app_user`.
2. On **Production VPS**:
   - Install `deploy/nginx/upstream-blue.conf`, `upstream-green.conf` into `/etc/nginx/ticketflow/`.
   - Create initial symlink: `sudo ln -sfn /etc/nginx/ticketflow/upstream-blue.conf /etc/nginx/ticketflow/active-upstream.conf`.
   - Install `deploy/nginx/ticketflow-prod.conf` in `/etc/nginx/sites-available/ticketflow`, enable it, and run `sudo nginx -t && sudo systemctl reload nginx`.

## Step 3: Publish Baseline `v1.0.0`
```powershell
git tag v1.0.0
git push origin v1.0.0
```
Wait for `ci-baseline.yml` to finish and verify that Release `v1.0.0` contains:
- `release-manifest.json`
- `migrate.sql` & `migrate.sql.sha256`
- `docker-compose.slot.yml`

## Step 4: Follow Your AI Tutor Through Milestones 1–3 & Experiments
- **Milestone 1:** Build `check-destructive-sql.sh`, `cd-zero-downtime-db.yml`, `v2.0.0` (Expand + Dual-Write), and batched `backfill-customer-names.sql` under live write load (`load-probe.sh`).
- **Milestone 2:** Write live orders on `v2.0.0`, run `rollback-safe.yml` to `v1.0.0` (prove 0 lost rows!), then ship Emergency Hotfix `v2.0.1` through the full CI/CD pipeline.
- **Milestone 3:** Ship `v2.2.0` (stop reading/writing `CustomerName`), verify zero v1/v2.0 containers remain, then run `v3.0.0` Contract migration with `allow_contract_migration=true`.
