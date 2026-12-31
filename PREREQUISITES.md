# PREREQUISITES — Lesson 09

## Local Workstation (Windows)
- `.NET 10 SDK` (verified via `dotnet --list-sdks`)
- `Node.js` (for Angular verification) + `Git` + `GitHub CLI (gh)`
- Optional: Docker Desktop (for local container verification)

## Dual VPS Requirements (Staging VPS + Production VPS)
- Ubuntu 22.04/24.04 LTS, **RAM >= 2 GB** (mandatory for SQL Server Linux container; 4 GB recommended for Production Blue-Green + SQL Server)
- Docker Engine + Docker Compose v2 + Nginx installed
- Hardened non-root user `deployer` with:
  - Separate Ed25519 SSH keys per VPS (`deploy_staging_ed25519` != `deploy_prod_ed25519`)
  - Minimal `sudoers.d/ticketflow-deployer` allowing ONLY `/usr/sbin/nginx -t` and `/usr/bin/systemctl reload nginx`
  - `ufw` allowing ONLY `22/tcp`, `80/tcp`, `443/tcp` (port `1433`, `5001`, `5002`, `5101`, `5102` MUST remain bound to `127.0.0.1`!)

## GitHub Environments Configuration (Public Repo on GitHub Free)
Create two Environments: **`staging`** and **`production`** (with **Required Reviewers** enabled on `production` + Deployment Tag Rule `v*.*.*`).

Set the following **Environment Secrets** (NEVER at Repository level!) independently for `staging` and `production`:
- `VPS_SSH_KEY` (private Ed25519 key for that VPS)
- `TF_MIGRATOR_PASSWORD` (SQL Server `tf_migrator` password for that VPS)
- `TF_APP_PASSWORD` (SQL Server `tf_app_user` password for that VPS)

Set the following **Environment Variables** independently for `staging` and `production`:
- `VPS_HOST` (IP or domain of that VPS)
- `VPS_USER` (`deployer`)
- `VPS_KNOWN_HOSTS` (output of `ssh-keyscan -H <VPS_HOST>`)
- `APP_PUBLIC_URL` (`http://<VPS_HOST>`)
