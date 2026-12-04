#!/bin/bash
#
# analyse-logs.sh: Analyse CloudByte application logs.
# Author: Vinod Kumar
# Created: 2026-12-04
# Purpose: Summarise log severity levels, identify the busiest hour,
#          and list critical events.
# Usage: sudo bash scripts/analyse-logs.sh

set -eo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "Error: analyse-logs.sh must be run as root."
    echo "Hint: sudo bash $0"
    exit 1
fi

LOG="/logs/cloudbyte-app.log"

if [ ! -f "$LOG" ]; then
    echo "Error: Log file not found: $LOG"
    exit 1
fi

TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')
REPORT="/logs/reports/log-analysis-${TIMESTAMP}.txt"

{
    echo "======================================"
    echo "       CloudByte Log Analysis"
    echo "======================================"
    echo
    echo "Source log: $LOG"
    echo "Total log entries: $(wc -l < "$LOG")"
    echo "Report generated: $(date)"
    echo

    echo "--------------------------------------"
    echo "1. Severity Summary"
    echo "--------------------------------------"

    awk '{ print $3 }' "$LOG" | sort | uniq -c | sort -rn

    echo
    echo "--------------------------------------"
    echo "2. Busiest Hour"
    echo "--------------------------------------"

    awk '{ print $2 }' "$LOG" | cut -c1-2 | sort | uniq -c | sort -rn | head -1

    echo
    echo "--------------------------------------"
    echo "3. Critical Events"
    echo "--------------------------------------"

    grep '\[CRITICAL\]' "$LOG" || echo "(none)"

    echo
    echo "======================================"
    echo "End of CloudByte Log Analysis"
    echo "======================================"

} | tee "$REPORT"

echo
echo "Report saved to: $REPORT"
