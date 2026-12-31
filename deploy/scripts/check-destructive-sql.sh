#!/usr/bin/env bash
# ==============================================================================
# TODO (Milestone 1 - Student Implementation Required!)
# Automated Destructive-SQL Guardrail for Zero-Downtime Expand-Contract CD
#
# Usage:
#   ./check-destructive-sql.sh <path_to_migrate.sql> [allow_contract_migration: true|false]
#
# Requirements:
#   1. Inspect the generated idempotent migrate.sql file BEFORE running it on Staging/Production.
#   2. Detect destructive / backward-incompatible SQL patterns that break N / N-1 coexistence:
#      - DROP COLUMN
#      - DROP TABLE
#      - sp_rename / EXEC sp_rename
#      - ALTER TABLE ... ALTER COLUMN ... NOT NULL (without safe expand/backfill contract phase)
#      - TRUNCATE TABLE
#   3. Ignore commented lines (lines starting with --) to avoid false positives.
#   4. If ANY destructive statement is found AND allow_contract_migration != "true":
#      - Print the offending line numbers and SQL statements clearly.
#      - Exit with non-zero code (exit 1) to block the pipeline!
#   5. If allow_contract_migration == "true":
#      - Print an explicit audit warning that Contract Phase was explicitly approved and exit 0.
# ==============================================================================
set -euo pipefail

SQL_FILE="${1:?Usage: check-destructive-sql.sh <migrate.sql> [allow_contract_migration]}"
ALLOW_CONTRACT="${2:-false}"

if [[ ! -f "${SQL_FILE}" ]]; then
  echo "ERROR: SQL file not found: ${SQL_FILE}" >&2
  exit 1
fi

echo "TODO: Implement destructive SQL detection in check-destructive-sql.sh (Milestone 1)!"
exit 1
