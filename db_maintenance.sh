#!/usr/bin/env bash
# db_maintenance.sh
# Purpose: Automate database backups, optimize tables, and purge old dumps.
# Works with MySQL/MariaDB (uses mysqldump + mysql client).
# Usage:   ./db_maintenance.sh
# Env:     DB_USER, DB_PASS, DB_NAME, BACKUP_DIR, DAYS_TO_KEEP

set -euo pipefail

# ---- Config (override with env vars) ----
DB_USER="${DB_USER:-root}"
DB_PASS="${DB_PASS:-}"
DB_HOST="${DB_HOST:-localhost}"
DB_NAME="${DB_NAME:-}"
BACKUP_DIR="${BACKUP_DIR:-/tmp/db_backups}"
DAYS_TO_KEEP="${DAYS_TO_KEEP:-7}"
LOG_FILE="${LOG_FILE:-/tmp/db_maintenance.log}"

log() { echo "[$(date +%Y-%m-%d_%H:%M:%S)] $*" | tee -a "$LOG_FILE"; }

if [[ -z "$DB_NAME" ]]; then
    log "ERROR: DB_NAME is required. Example: DB_NAME=mydb ./db_maintenance.sh"
    exit 1
fi

mkdir -p "$BACKUP_DIR"

# ---- 1. Dump the database ----
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
DUMP_FILE="$BACKUP_DIR/${DB_NAME}_${TIMESTAMP}.sql.gz"

log "Starting backup of database '$DB_NAME' to $DUMP_FILE ..."

# Use MYSQL_PWD env var so password isn't visible in 'ps'
export MYSQL_PWD="$DB_PASS"
mysqldump -h "$DB_HOST" -u "$DB_USER" \
    --single-transaction --routines --triggers --events \
    "$DB_NAME" | gzip > "$DUMP_FILE"

log "Backup complete: $(du -h "$DUMP_FILE" | cut -f1)"

# ---- 2. Optimize tables ----
log "Optimizing tables in '$DB_NAME' ..."
mysqlcheck -h "$DB_HOST" -u "$DB_USER" --optimize "$DB_NAME" | tee -a "$LOG_FILE"

# ---- 3. Purge backups older than N days ----
log "Purging backups older than $DAYS_TO_KEEP days in $BACKUP_DIR ..."
find "$BACKUP_DIR" -name "${DB_NAME}_*.sql.gz" -type f \
    -mtime +"$DAYS_TO_KEEP" -print -delete | tee -a "$LOG_FILE"

log "Maintenance finished."

# ---- 4. Sample cron entry (for your notes) ----
# Run daily at 2 AM:  0 2 * * * DB_NAME=mydb DB_USER=root DB_PASS=secret /home/ubuntu/devops-bash-assignment/db_maintenance.sh
