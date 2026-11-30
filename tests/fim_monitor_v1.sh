
#!/bin/bash

# File Integrity Monitoring System
# Phase 3 - Core Detection Engine

set -o pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASELINE="$PROJECT_DIR/baseline/baseline.sha256"

cd "$PROJECT_DIR" || exit 1

unchanged=0
modified=0
deleted=0
new_files=0
errors=0

echo "======================================"
echo "   FILE INTEGRITY MONITORING SYSTEM"
echo "======================================"
echo "Scan Time: $(date)"
echo "--------------------------------------"

if [[ ! -s "$BASELINE" || ! -r "$BASELINE" ]]; then
    echo "[ERROR] Baseline missing, empty or unreadable."
    exit 1
fi

if [[ ! -d monitored_files ]]; then
    echo "[ERROR] Monitored directory missing."
    exit 1
fi

declare -A known_files

# Check files recorded in the baseline

while read -r old_hash file_path; do

    [[ -z "$file_path" ]] && continue

    known_files["$file_path"]=1

    if [[ ! -e "$file_path" ]]; then

        echo "[DELETED] $file_path"
        ((deleted++))

    elif [[ ! -f "$file_path" || -L "$file_path" ]]; then

        echo "[ERROR] Unexpected file type: $file_path"
        ((errors++))

    elif current_hash=$(sha256sum < "$file_path"); then

        current_hash="${current_hash%% *}"

        if [[ "$old_hash" == "$current_hash" ]]; then

            echo "[UNCHANGED] $file_path"
            ((unchanged++))

        else

            echo "[MODIFIED] $file_path"
            ((modified++))

        fi

    else

        echo "[ERROR] Cannot hash: $file_path"
        ((errors++))

    fi

done < "$BASELINE"

# Detect newly created files

shopt -s nullglob dotglob

for file_path in monitored_files/*; do

    [[ -f "$file_path" && ! -L "$file_path" ]] || continue

    if [[ -z "${known_files[$file_path]+exists}" ]]; then

        echo "[NEW FILE] $file_path"
        ((new_files++))

    fi

done

# Display scan summary

echo "--------------------------------------"
echo "           SCAN SUMMARY"
echo "--------------------------------------"
echo "Unchanged Files : $unchanged"
echo "Modified Files  : $modified"
echo "Deleted Files   : $deleted"
echo "New Files       : $new_files"
echo "Scan Errors     : $errors"

total_alerts=$((modified + deleted + new_files))

echo "Total Alerts    : $total_alerts"
echo "--------------------------------------"

if (( errors > 0 )); then
    echo "STATUS: SCAN INCOMPLETE"
    exit 2
elif (( total_alerts > 0 )); then
    echo "STATUS: INTEGRITY VIOLATION DETECTED"
    exit 1
else
    echo "STATUS: ALL FILES SECURE"
    exit 0
fi
