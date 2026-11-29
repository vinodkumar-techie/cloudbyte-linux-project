#!/bin/bash

# CloudByte Backup Cleanup Script

set -eo pipefail

BACKUP_DIR="/shared/backups"
RETENTION_DAYS=7
PREVIEW=false

# Check for root privileges
if [[ $EUID -ne 0 ]]; then
    echo "Please run this script with sudo."
    exit 1
fi

# Process command-line options
while [[ $# -gt 0 ]]; do
    case "$1" in
        --preview)
            PREVIEW=true
            shift
            ;;
        --help)
            echo "Usage: $0 [--preview]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Check backup directory
if [[ ! -d "$BACKUP_DIR" ]]; then
    echo "Backup directory does not exist: $BACKUP_DIR"
    exit 1
fi

echo "Searching for backups older than $RETENTION_DAYS days..."

if [[ "$PREVIEW" == true ]]; then
    echo "PREVIEW MODE: The following files would be deleted:"
    find "$BACKUP_DIR" -type f -name "cloudbyte-backup-*.tar.gz" -mtime +"$RETENTION_DAYS" -print
else
    echo "Deleting old backups..."
    find "$BACKUP_DIR" -type f -name "cloudbyte-backup-*.tar.gz" -mtime +"$RETENTION_DAYS" -print -delete
    echo "Backup cleanup completed."
fi
