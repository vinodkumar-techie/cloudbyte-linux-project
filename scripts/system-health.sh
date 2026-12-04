#!/bin/bash
#
# CloudByte System Health Dashboard
# Author: Vinod Kumar
# Created: 2026-12-04
# Purpose: Monitor system health, check services, and generate health reports.
# Usage: sudo bash scripts/system-health.sh
#

set -eo pipefail

# Ensure the script runs with root privileges.
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: Please run this script with sudo."
    exit 1
fi
# Configuration settings
REPORT_DIR=/logs/health-reports
ARCHIVE_DIR="$REPORT_DIR/archive"

# Create the report and archive directories if they do not exist.
mkdir -p "$ARCHIVE_DIR"

# Generate a unique report filename using the current date and time.
REPORT="$REPORT_DIR/health-$(date +%F-%H%M%S).txt"

# Services to monitor.
SERVICES="crond sshd"

# Disk usage alert threshold (percentage).
DISK_THRESHOLD=80
# Generate the system health report.
{
    printf '%s\n' "========================================"
    printf '%s\n' "       CLOUDBYTE SYSTEM HEALTH REPORT"
    printf '%s\n' "========================================"
    printf 'Date: %s\n' "$(date)"
    printf 'Host: %s\n' "$(hostname)"

    printf '\n%s\n' "--- Uptime and load ---"
    uptime

    printf '\n%s\n' "--- Memory ---"
    free -h

    printf '\n%s\n' "--- Disk ---"
    df -h

    printf '\n%s\n' "--- Top processes by CPU ---"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

    printf '\n%s\n' "--- Services ---"
    for svc in $SERVICES; do
        status=$(systemctl is-active "$svc" || true)
        printf '%-12s %s\n' "$svc" "$status"
    done

    printf '\n%s\n' "--- Logged-in users ---"
    who

} | tee "$REPORT"
# Check system health and generate alerts.
{
    printf '\n%s\n' "--- Alerts ---"

    ALERT_COUNT=0

    # Check root filesystem disk usage.
    disk_use=$(df --output=pcent / | tail -1 | tr -d ' %')

    if [ "$disk_use" -ge "$DISK_THRESHOLD" ]; then
        printf 'ALERT: Disk usage is %s%% (threshold: %s%%)\n' \
            "$disk_use" "$DISK_THRESHOLD"
        ALERT_COUNT=$((ALERT_COUNT + 1))
    fi

    # Check for zombie processes.
    zombies=$(ps -eo stat= | grep -c '^Z' || true)

    if [ "$zombies" -gt 0 ]; then
        printf 'ALERT: %s zombie process(es) detected\n' "$zombies"
        ALERT_COUNT=$((ALERT_COUNT + 1))
    fi

    # Check whether monitored services are active.
    for svc in $SERVICES; do
        if ! systemctl is-active --quiet "$svc"; then
            printf 'ALERT: Service %s is not active\n' "$svc"
            ALERT_COUNT=$((ALERT_COUNT + 1))
        fi
    done

    # Display final alert status.
    if [ "$ALERT_COUNT" -eq 0 ]; then
        printf '%s\n' "No alerts. All checks within thresholds."
    else
        printf 'Total alerts: %s\n' "$ALERT_COUNT"
    fi

} | tee -a "$REPORT"
# Archive health reports older than seven days.
find "$REPORT_DIR" -maxdepth 1 -name 'health-*.txt' -mtime +7 -exec mv {} "$ARCHIVE_DIR"/ \;

echo "Health report saved to: $REPORT"
