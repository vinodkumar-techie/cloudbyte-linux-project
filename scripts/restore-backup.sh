#!/bin/bash
#
# restore-backup.sh: CloudByte interactive restore tool.
# Author: Vinod Kumar
# Created: 2026-12-04
# Purpose: Restore files from a selected CloudByte backup archive.
# Usage: sudo bash scripts/restore-backup.sh
#

set -eo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "Run with sudo." >&2
    exit 1
fi

BACKUP_DIR=/shared/backups
DEFAULT_PATH="/tmp/restore-$(date +%F-%H%M%S)"

# Check whether backups exist
if ! compgen -G "$BACKUP_DIR/cloudbyte-backup-*.tar.gz" > /dev/null; then
    echo "No backup archives found in $BACKUP_DIR." >&2
    exit 1
fi

echo "Available backups in $BACKUP_DIR:"

PS3="Pick a number (or Ctrl-D to cancel): "

select ARCHIVE in "$BACKUP_DIR"/cloudbyte-backup-*.tar.gz; do
    if [ -n "$ARCHIVE" ]; then
        break
    fi
    echo "Not a valid choice. Try again."
done

if [ -z "${ARCHIVE:-}" ]; then
    echo "Cancelled."
    exit 0
fi

# Ask for extraction path
read -rp "Extract path [default: $DEFAULT_PATH]: " EXTRACT_DIR

if [ -z "$EXTRACT_DIR" ]; then
    EXTRACT_DIR="$DEFAULT_PATH"
fi

# Protect live data
case "$EXTRACT_DIR" in
    /shared|/shared/*)
        echo "Refusing to extract over /shared." >&2
        exit 1
        ;;
esac

# Prevent accidental overwrite of an existing directory
if [ -e "$EXTRACT_DIR" ]; then
    echo "Destination already exists. Choose a new directory." >&2
    exit 1
fi

# Confirmation function
confirm() {
    local prompt="$1"
    read -rp "$prompt [y/N] " reply
    case "$reply" in
        y|Y|yes|Yes) return 0 ;;
        *) return 1 ;;
    esac
}

if ! confirm "Extract $ARCHIVE to $EXTRACT_DIR?"; then
    echo "Cancelled."
    exit 0
fi

# Restore with automatic cleanup on failure
cleanup() {
    if [ -d "$EXTRACT_DIR" ]; then
        rm -rf -- "$EXTRACT_DIR"
        echo "Cleanup: removed partial extract $EXTRACT_DIR" >&2
    fi
}

trap cleanup EXIT ERR INT

mkdir -p "$EXTRACT_DIR"
tar -xzf "$ARCHIVE" -C "$EXTRACT_DIR"

trap - EXIT ERR INT

echo "Restored to $EXTRACT_DIR."
echo "Verify with: ls $EXTRACT_DIR/shared/"
