#!/usr/bin/env bash
# file_cleanup.sh
# Purpose: Archive or delete files older than X days in a target directory.
# Usage:   ./file_cleanup.sh <target_dir> <days> [archive|delete]
# Example: ./file_cleanup.sh /tmp 30 archive

set -euo pipefail

# ---- Input validation ----
TARGET_DIR="${1:-}"
DAYS="${2:-}"
ACTION="${3:-archive}"
ARCHIVE_DIR="${ARCHIVE_DIR:-/tmp/cleanup_archives}"

if [[ -z "$TARGET_DIR" || -z "$DAYS" ]]; then
    echo "Usage: $0 <target_dir> <days> [archive|delete]"
    exit 1
fi

if [[ ! -d "$TARGET_DIR" ]]; then
    echo "ERROR: '$TARGET_DIR' is not a valid directory."
    exit 1
fi

if ! [[ "$DAYS" =~ ^[0-9]+$ ]]; then
    echo "ERROR: days must be a positive integer."
    exit 1
fi

if [[ "$ACTION" != "archive" && "$ACTION" != "delete" ]]; then
    echo "ERROR: action must be 'archive' or 'delete'."
    exit 1
fi

# ---- Safety: never wipe root or home root ----
case "$TARGET_DIR" in
    /|/home|/etc|/usr|/var) echo "REFUSING to run on $TARGET_DIR for safety."; exit 1 ;;
esac

echo "=== File Cleanup Starting: $(date) ==="
echo "Target: $TARGET_DIR | Older than: $DAYS days | Action: $ACTION"

# ---- Count what we're about to touch ----
COUNT=$(find "$TARGET_DIR" -type f -mtime +"$DAYS" | wc -l)
echo "Found $COUNT file(s) older than $DAYS days."

if [[ "$COUNT" -eq 0 ]]; then
    echo "Nothing to do. Exiting."
    exit 0
fi

# ---- Perform action ----
if [[ "$ACTION" == "archive" ]]; then
    mkdir -p "$ARCHIVE_DIR"
    TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
    ARCHIVE_FILE="$ARCHIVE_DIR/cleanup_${TIMESTAMP}.tar.gz"

    echo "Archiving to $ARCHIVE_FILE ..."
    find "$TARGET_DIR" -type f -mtime +"$DAYS" -print0 \
        | tar -czf "$ARCHIVE_FILE" --null -T - \
        && find "$TARGET_DIR" -type f -mtime +"$DAYS" -delete
    echo "Archived and removed $COUNT file(s)."
else
    echo "Deleting files permanently ..."
    find "$TARGET_DIR" -type f -mtime +"$DAYS" -delete
    echo "Deleted $COUNT file(s)."
fi

echo "=== File Cleanup Finished: $(date) ==="
