#!/bin/bash

# CloudByte System Health Dashboard Verification

set -e

PASS=0
FAIL=0

pass() {
    echo "  [PASS] $1"
    PASS=$((PASS + 1))
}

fail() {
    echo "  [FAIL] $1"
    FAIL=$((FAIL + 1))
}

echo "========================================"
echo "  CLOUDBYTE HEALTH DASHBOARD VERIFICATION"
echo "========================================"
echo ""
# 1. Check that the health script exists and is executable.
SCRIPT="scripts/system-health.sh"

if [ -x "$SCRIPT" ]; then
    pass "Health script exists and is executable"
else
    fail "Health script missing or not executable"
fi

# 2. Check that the health report directory exists.
REPORT_DIR="/logs/health-reports"

if [ -d "$REPORT_DIR" ]; then
    pass "Health report directory exists"
else
    fail "Health report directory missing"
fi

# 3. Find the latest health report.
LATEST_REPORT=$(find "$REPORT_DIR" -maxdepth 1 -name 'health-*.txt' -type f 2>/dev/null | sort | tail -n 1)

if [ -n "$LATEST_REPORT" ]; then
    pass "Health report exists"
else
    fail "No health report found"
fi
# 4-10. Check that the report contains all seven required sections.
for section in \
    "--- Uptime and load ---" \
    "--- Memory ---" \
    "--- Disk ---" \
    "--- Top processes by CPU ---" \
    "--- Services ---" \
    "--- Logged-in users ---" \
    "--- Alerts ---"
do
    if [ -n "$LATEST_REPORT" ] && grep -Fq -- "$section" "$LATEST_REPORT" 2>/dev/null; then
        pass "Report contains: $section"
    else
        fail "Report missing section: $section"
    fi
done
# 11. Check that the archive directory exists.
ARCHIVE_DIR="/logs/health-reports/archive"

if [ -d "$ARCHIVE_DIR" ]; then
    pass "Archive directory exists"
else
    fail "Archive directory missing"
fi

# 12. Check that the health dashboard cron job is configured.
CRON_ENTRY="0 */2 * * * /home/ec2-user/cloud-course/linux-project/scripts/system-health.sh"

if sudo crontab -l 2>/dev/null | grep -Fq -- "$CRON_ENTRY"; then
    pass "Health dashboard cron job is configured"
else
    fail "Health dashboard cron job missing or incorrect"
fi
# 13. Check that the cron job uses an absolute script path.
if sudo crontab -l 2>/dev/null | grep -Fq "/home/ec2-user/cloud-course/linux-project/scripts/system-health.sh"; then
    pass "Cron job uses an absolute script path"
else
    fail "Cron job does not use the expected absolute path"
fi

# 14. Check that the health report contains the final alert status.
if [ -n "$LATEST_REPORT" ] && grep -Eq "No alerts\. All checks within thresholds\.|Total alerts: [0-9]+" "$LATEST_REPORT"; then
    pass "Health report contains a final alert status"
else
    fail "Health report is missing its final alert status"
fi

echo ""
echo "========================================"
echo "  VERIFICATION SUMMARY"
echo "========================================"
echo "Passed: $PASS"
echo "Failed: $FAIL"
echo "Total:  $((PASS + FAIL))"

if [ "$FAIL" -eq 0 ]; then
    echo ""
    echo "SUCCESS: All health dashboard checks passed!"
    exit 0
else
    echo ""
    echo "ERROR: Some health dashboard checks failed."
    exit 1
fi
