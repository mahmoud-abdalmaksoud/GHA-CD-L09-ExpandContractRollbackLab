#!/usr/bin/env bash
# ==============================================================================
# Baseline Pre-Migration Backup + Verified Idempotent Migration (Lesson 08)
# Uses sqlcmd -b so ANY SQL error immediately fails the CD pipeline!
# ==============================================================================
set -euo pipefail

RELEASE_TAG="${1:?Usage: backup-and-migrate.sh <release_tag> <migrate_sql_path>}"
MIGRATE_SQL="${2:?Path to migrate.sql is required}"
SQL_CONTAINER="${SQL_CONTAINER:-ticketflow-sql}"
DB_NAME="${DB_NAME:-TicketFlowDb}"

: "${TF_MIGRATOR_PASSWORD:?TF_MIGRATOR_PASSWORD env var is required}"

TIMESTAMP="$(date -u +%Y%m%d_%H%M%S)"
BACKUP_FILE="/var/opt/mssql/backups/${DB_NAME}_${RELEASE_TAG}_${TIMESTAMP}.bak"

echo "[1/4] Taking verified pre-migration backup: ${BACKUP_FILE}"
docker exec "${SQL_CONTAINER}" /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U tf_migrator -P "${TF_MIGRATOR_PASSWORD}" -C -b \
  -Q "BACKUP DATABASE [${DB_NAME}] TO DISK = N'${BACKUP_FILE}' WITH CHECKSUM, INIT;"

echo "[2/4] Verifying backup integrity with RESTORE VERIFYONLY..."
docker exec "${SQL_CONTAINER}" /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U tf_migrator -P "${TF_MIGRATOR_PASSWORD}" -C -b \
  -Q "RESTORE VERIFYONLY FROM DISK = N'${BACKUP_FILE}' WITH CHECKSUM;"

echo "[3/4] Applying idempotent EF Core migration script: ${MIGRATE_SQL}"
docker cp "${MIGRATE_SQL}" "${SQL_CONTAINER}:/tmp/migrate.sql"
docker exec "${SQL_CONTAINER}" /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -d "${DB_NAME}" -U tf_migrator -P "${TF_MIGRATOR_PASSWORD}" -C -b \
  -i /tmp/migrate.sql
docker exec -u 0 "${SQL_CONTAINER}" rm -f /tmp/migrate.sql || true

echo "[4/4] Recording applied migrations from __EFMigrationsHistory:"
docker exec "${SQL_CONTAINER}" /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -d "${DB_NAME}" -U tf_migrator -P "${TF_MIGRATOR_PASSWORD}" -C -b \
  -Q "SELECT MigrationId FROM [__EFMigrationsHistory] ORDER BY MigrationId;"

echo "Backup and migration completed successfully for ${RELEASE_TAG}."
