#!/usr/bin/env bash
# ==============================================================================
# Automated Destructive-SQL Guardrail for Zero-Downtime Expand-Contract CD
# Blocks backward-incompatible SQL statements that break N / N-1 coexistence
# unless allow_contract_migration=true is explicitly passed (Phase 3 - Contract).
#
# Usage:
#   ./check-destructive-sql.sh <path_to_migrate.sql> [allow_contract_migration: true|false]
# ==============================================================================
set -euo pipefail

SQL_FILE="${1:?Usage: check-destructive-sql.sh <migrate.sql> [allow_contract_migration]}"
ALLOW_CONTRACT="${2:-false}"

if [[ ! -f "${SQL_FILE}" ]]; then
  echo "ERROR: SQL file not found: ${SQL_FILE}" >&2
  exit 1
fi

ALLOW_LOWER="$(echo "${ALLOW_CONTRACT}" | tr '[:upper:]' '[:lower:]')"

# Detect destructive / backward-incompatible DDL patterns while ignoring '--' comment lines.
# Patterns checked (case-insensitive):
#   - DROP COLUMN
#   - DROP TABLE
#   - sp_rename (including EXEC sp_rename / dbo.sp_rename)
#   - TRUNCATE TABLE
#   - ALTER COLUMN ... NOT NULL (tightening nullability without Expand/Backfill/Contract)
DESTRUCTIVE_PATTERN='DROP[[:space:]]+COLUMN|DROP[[:space:]]+TABLE|(^|[^a-z0-9_])sp_rename([^a-z0-9_]|$)|TRUNCATE[[:space:]]+TABLE|ALTER[[:space:]]+COLUMN.*NOT[[:space:]]+NULL'

MATCHES="$(awk -v pat="${DESTRUCTIVE_PATTERN}" '
  {
    line = $0
    sub(/^[[:space:]]+/, "", line)
    if (line ~ /^--/) next
    # Strip trailing single-line comment outside quotes (best-effort)
    code = $0
    sub(/--.*/, "", code)
    if (tolower(code) ~ tolower(pat)) {
      printf "Line %d: %s\n", NR, $0
    }
  }
' "${SQL_FILE}")"

if [[ -z "${MATCHES}" ]]; then
  echo "PASS: No destructive SQL statements detected in '${SQL_FILE}'. Safe for N / N-1 coexistence."
  exit 0
fi

echo "------------------------------------------------------------------------------"
echo "DETECTED DESTRUCTIVE / BACKWARD-INCOMPATIBLE SQL IN: ${SQL_FILE}"
echo "------------------------------------------------------------------------------"
echo "${MATCHES}"
echo "------------------------------------------------------------------------------"

if [[ "${ALLOW_LOWER}" == "true" ]]; then
  echo "AUDIT WARNING: allow_contract_migration=true was explicitly approved!"
  echo "Proceeding with Contract Phase migration. Ensure NO N-1 containers remain active."
  exit 0
fi

echo "BLOCKED: Destructive SQL is forbidden during Expand/Dual-Write phases!" >&2
echo "To execute an approved Phase 3 Contract migration, re-run with allow_contract_migration=true." >&2
exit 1
