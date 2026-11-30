
#!/bin/bash

# File Integrity Monitoring System
# Version 2.0 - Security Logging and Severity

set -o pipefail
umask 077

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASELINE="$PROJECT_DIR/baseline/baseline.sha256"
LOG_FILE="$PROJECT_DIR/logs/fim_events.log"

cd "$PROJECT_DIR" || exit 2

mkdir -p logs || exit 2
touch "$LOG_FILE" || exit 2
chmod 600 "$LOG_FILE" || exit 2

# Terminal colors

RED=''
YELLOW=''
GREEN=''
RESET=''

if [[ -t 1 ]]; then
    RED=$'\033[0;31m'
    YELLOW=$'\033[0;33m'
    GREEN=$'\033[0;32m'
    RESET=$'\033[0m'
fi

# Scan counters

unchanged=0
modified=0
deleted=0
new_files=0
errors=0

# Security event logging function

log_event() {

    local severity="$1"
    local event="$2"
    local file_path="$3"
    local timestamp
    local color

    timestamp=$(date '+%Y-%m-%d %H:%M:%S %z')

    case "$severity" in
        HIGH) color="$RED" ;;
        MEDIUM) color="$YELLOW" ;;
        INFO) color="$GREEN" ;;
        ERROR) color="$RED" ;;
        *) color="$RESET" ;;
    esac

    printf '%s[%s] [%s] %s%s\n' \
        "$color" "$severity" "$event" \
        "$file_path" "$RESET"

    printf '%s | %s | %s | %s\n' \
        "$timestamp" "$severity" \
        "$event" "$file_path" >> "$LOG_FILE" || {
            echo "ERROR: Unable to write security log." >&2
            exit 2
        }
}

# Scan header

echo "======================================"
echo "   FILE INTEGRITY MONITORING SYSTEM"
echo "              Version 2.0"
echo "======================================"
echo "Scan Time: $(date)"
echo "--------------------------------------"

log_event INFO SCAN_STARTED "-"

# Validate monitoring environment

if [[ ! -s "$BASELINE" || ! -r "$BASELINE" ]]; then
    log_event ERROR BASELINE_UNAVAILABLE "$BASELINE"
    exit 2
fi

if [[ ! -d monitored_files ]]; then
    log_event ERROR DIRECTORY_MISSING "monitored_files"
    exit 2
fi

declare -A known_files

# Check baseline files

while read -r old_hash file_path; do

    [[ -z "$file_path" ]] && continue

    known_files["$file_path"]=1

    if [[ -L "$file_path" ]]; then

        log_event ERROR UNEXPECTED_SYMLINK "$file_path"
        ((errors++))

    elif [[ ! -e "$file_path" ]]; then

        log_event HIGH DELETED "$file_path"
        ((deleted++))

    elif [[ ! -f "$file_path" ]]; then

        log_event ERROR UNEXPECTED_FILE_TYPE "$file_path"
        ((errors++))

    elif current_hash=$(sha256sum < "$file_path"); then

        current_hash="${current_hash%% *}"

        if [[ "$old_hash" == "$current_hash" ]]; then

            log_event INFO UNCHANGED "$file_path"
            ((unchanged++))

        else

            log_event MEDIUM MODIFIED "$file_path"
            ((modified++))

        fi

    else

        log_event ERROR HASH_FAILED "$file_path"
        ((errors++))

    fi

done < "$BASELINE"

# Detect new files

shopt -s nullglob dotglob

for file_path in monitored_files/*; do

    [[ -f "$file_path" && ! -L "$file_path" ]] || continue

    if [[ -z "${known_files[$file_path]+exists}" ]]; then

        log_event MEDIUM NEW_FILE "$file_path"
        ((new_files++))

    fi

done

# Scan summary

total_alerts=$((modified + deleted + new_files))

echo "--------------------------------------"
echo "           SCAN SUMMARY"
echo "--------------------------------------"

echo "Unchanged Files : $unchanged"
echo "Modified Files  : $modified"
echo "Deleted Files   : $deleted"
echo "New Files       : $new_files"
echo "Scan Errors     : $errors"
echo "Total Alerts    : $total_alerts"

echo "--------------------------------------"

log_event INFO SCAN_SUMMARY \
    "unchanged=$unchanged modified=$modified deleted=$deleted new=$new_files errors=$errors alerts=$total_alerts"

if (( errors > 0 )); then

    log_event ERROR SCAN_INCOMPLETE "-"
    exit 2

elif (( total_alerts > 0 )); then

    log_event MEDIUM INTEGRITY_VIOLATION "-"
    exit 1

else

    log_event INFO INTEGRITY_VERIFIED "-"
    exit 0

fi

