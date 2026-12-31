# LESSON-CONTEXT — Lesson 09

- **Lesson ID:** `L09`
- **Title:** Zero-Downtime Schema Evolution (Expand-Contract), Safe Rollbacks & Emergency Fixes
- **Phase:** Phase 4 – Persistent Data Management & Delivery Resilience
- **Domain:** TicketFlow (`.NET 10 Web API` + `EF Core 10` + `SQL Server` + `Angular` + `Nginx Blue-Green`)
- **Core Goal:** Evolve `Orders.CustomerName` into `FirstName` + `LastName` across Blue-Green Production VPS with **0% dropped requests**, prove **Zero-Data-Loss App Rollback**, execute a **Pipeline-Only Emergency Hotfix**, and guard against accidental destructive SQL (`DROP COLUMN` / `sp_rename`).
- **Definition of Done:** Full Expand → Dual-Write/Backfill → Data-Safe Rollback → Emergency Hotfix → Approved Contract cycle verified with live load evidence (`0% errors`, `0 lost rows`) + Assessment >= 85% with zero security/data-loss vetoes.
