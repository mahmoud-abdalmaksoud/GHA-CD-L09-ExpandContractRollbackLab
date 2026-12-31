# GHA-CD-L09-ExpandContractRollbackLab (Starter Project)

**Lesson 09:** Zero-Downtime Schema Evolution (Expand-Contract), Safe Rollbacks & Emergency Fixes
**Authoritative Curriculum:** `Continuous-Delivery-Master-Learning-Plan.md` (`v1.0`)
**Primary Sources:**
- *Continuous Delivery* (Humble & Farley, 2010) — Chapter 12 (pp. 331–334, Fig. 12.1) & Chapter 10 (pp. 259–260, 262, 265–266)
- *GitHub Actions in Action* (Kaufmann, Bos, de Vries, 2024) — Chapter 9 (§9.3.6–§9.3.7, pp. 184–189)

## What Works Out of the Box (Baseline)
- `.NET 10 (LTS)` `TicketFlow.Api` with EF Core 10 + SQL Server `Orders` table (`v1.0.0` single-column `CustomerName`)
- `/health/live` (zero DB dependency) and `/health/ready` (SQL Server readiness probe)
- Isolated `xUnit` tests (`TicketFlow.UnitTests`)
- Lightweight `Angular` SPA with Build-Once runtime config (`/assets/config.json`)
- Baseline Docker Compose (`deploy/docker-compose.db.yml`, `deploy/docker-compose.slot.yml`) and Nginx Blue-Green templates
- Working `ci-baseline.yml` (builds API + Angular images by `@sha256` digest, generates idempotent `migrate.sql`, publishes GitHub Release)
- Working L06/L08 operational scripts (`backup-and-migrate.sh`, `detect-slots.sh`, `deploy-inactive-slot.sh`, `switch-traffic.sh`, `load-probe.sh`)

## What YOU Will Implement (TODOs)
1. **Milestone 1:** `deploy/scripts/check-destructive-sql.sh`, `deploy/scripts/backfill-customer-names.sql`, Expand Migration + Dual-Write (`v2.0.0`), and `.github/workflows/cd-zero-downtime-db.yml`.
2. **Milestone 2:** `.github/workflows/rollback-safe.yml` (Data-Safe Switchback with Zero Lost Rows) + Pipeline-Only Emergency Hotfix (`v2.0.1`).
3. **Milestone 3:** Read-New (`v2.2.0`) → Approved Contract Migration (`v3.0.0`) removing `CustomerName` with zero downtime.

Read `PREREQUISITES.md` and `LAB-GUIDE.md` before starting!
