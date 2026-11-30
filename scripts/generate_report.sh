
#!/bin/bash

# File Integrity Monitoring System
# Automated Security Report Generator

set -o pipefail
umask 077

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

LOG_FILE="$PROJECT_DIR/logs/fim_events.log"
REPORT_DIR="$PROJECT_DIR/reports"

TIMESTAMP=$(date '+%Y%m%d_%H%M%S_%N')

TXT_REPORT="$REPORT_DIR/fim_report_$TIMESTAMP.txt"
CSV_REPORT="$REPORT_DIR/fim_report_$TIMESTAMP.csv"

# Validate security logs

if [[ ! -s "$LOG_FILE" || ! -r "$LOG_FILE" ]]; then
    echo "[ERROR] Security log missing, empty or unreadable."
    exit 2
fi

mkdir -p "$REPORT_DIR" || exit 2

# Generate human-readable TXT report

awk -F ' \\| ' '
BEGIN {
    print "========================================"
    print "     FILE INTEGRITY SECURITY REPORT"
    print "========================================"
    print "Generated: " strftime("%Y-%m-%d %H:%M:%S %z")
    print "Scope: All recorded log events"
    print "----------------------------------------"
    print "SECURITY INCIDENT DETAILS"
    print "----------------------------------------"
}

$3 == "DELETED" ||
$3 == "MODIFIED" ||
$3 == "NEW_FILE" {

    print "Timestamp : " $1
    print "Severity  : " $2
    print "Event     : " $3
    print "File      : " $4
    print "----------------------------------------"

    incidents++

    if ($3 == "DELETED") deleted++
    if ($3 == "MODIFIED") modified++
    if ($3 == "NEW_FILE") created++

    if ($2 == "HIGH") high++
    if ($2 == "MEDIUM") medium++
}

$3 == "SCAN_STARTED" {
    scans++
}

$2 == "ERROR" {
    errors++
}

END {
    print "           SECURITY SUMMARY"
    print "========================================"
    print "Recorded Scans   : " scans+0
    print "Modified Events  : " modified+0
    print "Deleted Events   : " deleted+0
    print "New File Events  : " created+0
    print "High Severity    : " high+0
    print "Medium Severity  : " medium+0
    print "Error Events     : " errors+0
    print "Total Incidents  : " incidents+0
    print "========================================"
    print "Note: Repeated detections are counted."
}
' "$LOG_FILE" > "$TXT_REPORT" || exit 2

# Generate structured CSV report

awk -F ' \\| ' '

function csv(value) {
    gsub(/"/, "\"\"", value)
    return "\"" value "\""
}

BEGIN {
    print "Timestamp,Severity,Event,File"
}

$3 == "DELETED" ||
$3 == "MODIFIED" ||
$3 == "NEW_FILE" {

    print csv($1) "," csv($2) "," csv($3) "," csv($4)
}

' "$LOG_FILE" > "$CSV_REPORT" || exit 2

# Protect generated reports

chmod 600 "$TXT_REPORT" "$CSV_REPORT" || exit 2

# Display completion message

echo "========================================"
echo "      FIM REPORT GENERATOR"
echo "========================================"
echo "[SUCCESS] TXT report generated."
echo "[SUCCESS] CSV report generated."
echo ""
echo "TXT: $TXT_REPORT"
echo "CSV: $CSV_REPORT"
echo ""
echo "Report permissions: 600"
echo "========================================"
