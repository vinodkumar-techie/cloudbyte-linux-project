#!/bin/bash

#
# CloudByte Shared Directory Backup Script
# Author: Vinod Kumar
# Created: 2026-12-04
# Purpose: Create compressed backups of CloudByte shared directories.
# Usage: sudo bash scripts/backup-shared.sh
#

set -euo pipefail

BACKUP_DIR="/shared/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="$BACKUP_DIR/cloudbyte-backup-$TIMESTAMP.tar.gz"

# Cleanup function for failed or interrupted backups
cleanup() {
    if [[ -f "$ARCHIVE" ]]; then
        echo "Backup failed. Removing incomplete archive: $ARCHIVE" >&2
        rm -f "$ARCHIVE"
    fi
}

# Run cleanup on errors, exit, or interruption
trap cleanup EXIT ERR INT

# Create backup directory if it does not exist
mkdir -p "$BACKUP_DIR"

# Create compressed backup, excluding the backup directory itself
tar -czf "$ARCHIVE" \
    --exclude="$BACKUP_DIR" \
    -C / \
    shared/engineering \
    shared/marketing \
    shared/operations \
    shared/company-docs \
    logs/reports

# Backup completed successfully
trap - EXIT ERR INT

echo "Backup completed successfully: $ARCHIVE"
