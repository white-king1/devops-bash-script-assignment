#!/usr/bin/env bash
# backup_home.sh
# Purpose: Timestamped tar.gz backup with 7-day rotation.

set -euo pipefail

SOURCE="${SOURCE:-/home/ubuntu/data}"   # override: SOURCE=/path ./backup_home.sh
DEST="${DEST:-/tmp/backups}"
DAYS_TO_KEEP="${DAYS_TO_KEEP:-7}"

# 1. Ensure destination exists
mkdir -p "$DEST"

# 2. Create timestamped filename
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
FILENAME="backup_${TIMESTAMP}.tar.gz"

# 3. Perform backup
echo "Backing up $SOURCE to $DEST/$FILENAME ..."
tar -czf "$DEST/$FILENAME" "$SOURCE"

# 4. Cleanup old backups
echo "Cleaning up backups older than $DAYS_TO_KEEP days ..."
find "$DEST" -name "backup_*.tar.gz" -type f -mtime +"$DAYS_TO_KEEP" -delete

echo "Backup complete: $FILENAME"
