
#!/bin/bash
#
# verify-logs.sh: Verify CloudByte log analysis tools.
# Purpose: Check log generation, analysis, reports and cron scheduling.

PASS=0
FAIL=0

pass() {
    echo "[PASS] $1"
    ((PASS+=1))
}

fail() {
    echo "[FAIL] $1"
    ((FAIL+=1))
}

PROJECT="/home/ec2-user/cloud-course/linux-project"
LOG="/logs/cloudbyte-app.log"
REPORT_DIR="/logs/reports"
GENERATOR="$PROJECT/scripts/log-generator.sh"
ANALYSER="$PROJECT/scripts/analyse-logs.sh"

echo "======================================"
echo " CloudByte Section 7 Verification"
echo "======================================"
echo

# 1. Check both scripts exist and are executable.
if [ -x "$GENERATOR" ]; then
    pass "Log generator exists and is executable"
else
    fail "Log generator missing or not executable"
fi

if [ -x "$ANALYSER" ]; then
    pass "Log analyser exists and is executable"
else
    fail "Log analyser missing or not executable"
fi

# 2. Check application log exists and is not empty.
if [ -s "$LOG" ]; then
    pass "Application log exists and is not empty"
else
    fail "Application log missing or empty"
fi

# 3. Check all four severity levels.
for LEVEL in INFO WARN ERROR CRITICAL; do
    if grep -q "\[$LEVEL\]" "$LOG" 2>/dev/null; then
        pass "Log contains $LEVEL entries"
    else
        fail "Log does not contain $LEVEL entries"
    fi
done

# 4. Check that an analysis report exists.
LATEST_REPORT=$(find "$REPORT_DIR" -maxdepth 1 -type f \
    -name "log-analysis-*.txt" -printf '%T@ %p\n' 2>/dev/null |
    sort -nr | head -1 | cut -d' ' -f2-)

if [ -n "$LATEST_REPORT" ] && [ -s "$LATEST_REPORT" ]; then
    pass "Analysis report exists and is not empty"
else
    fail "Analysis report missing or empty"
fi

# 5. Check report sections.
if [ -n "$LATEST_REPORT" ]; then
    for SECTION in "Severity Summary" "Busiest Hour" "Critical Events"; do
        if grep -q "$SECTION" "$LATEST_REPORT"; then
            pass "Report contains $SECTION section"
        else
            fail "Report missing $SECTION section"
        fi
    done
else
    fail "Cannot check report sections"
    fail "Cannot check report sections"
    fail "Cannot check report sections"
fi

# 6. Check root crontab contains hourly analysis job.
if sudo crontab -l 2>/dev/null |
    grep -Fq "0 * * * * $ANALYSER"; then
    pass "Hourly analysis cron job is configured"
else
    fail "Hourly analysis cron job missing or incorrect"
fi

# 7. Check cron uses an absolute project path.
if sudo crontab -l 2>/dev/null |
    grep -Fq "/home/ec2-user/cloud-course/linux-project/scripts/analyse-logs.sh"; then
    pass "Cron job uses the absolute project path"
else
    fail "Cron job does not use the expected absolute path"
fi

echo
echo "======================================"
echo " Results: $PASS passed, $FAIL failed"
echo "======================================"

if [ "$FAIL" -gt 0 ]; then
    exit 1
fi

exit 0
