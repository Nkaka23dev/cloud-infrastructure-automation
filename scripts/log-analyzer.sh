#!/bin/bash
set -euo pipefail 

ENV_FILE="$(dirname "$0")/../.env"

if [ ! -f "$ENV_FILE" ]; then
    echo "Error: .env file not found."
    echo "Please create it from .env.example:"
    echo "  cp .env.example .env"
    exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

if [ -z "$APP_DIR" ]; then
    echo "Error: APP_DIR is not configured in .env"
    exit 1
fi

if [ -z "$REPORT_FILE" ]; then
    echo "Error: REPORT_FILE is not configured in .env"
    exit 1
fi

if [ ! -d "$APP_DIR" ]; then
    echo "Error: Log directory does not exist: $APP_DIR"
    exit 1
fi

ERROR_PATTERNS=("ERROR" "FATAL" "CRITICAL")

echo "Analysing log files" > "$REPORT_FILE"
echo "=======================" >> "$REPORT_FILE"

echo -e "\nList of log files updated in last 24 hours" >> "$REPORT_FILE"
LOG_FILES=$(find $APP_DIR -name "*.log" -mtime -1)
echo "$LOG_FILES" >> "$REPORT_FILE"
  
for LOG_FILE in $LOG_FILES; do
    echo -e "\n"
    # shellcheck disable=SC2129
    echo "====================================================================" >> "$REPORT_FILE"
    echo "================$LOG_FILE============================" >> "$REPORT_FILE"
    echo "====================================================================" >> "$REPORT_FILE"

    for PATTERN in "${ERROR_PATTERNS[@]}"; do
    # shellcheck disable=SC2129
    echo -e "\nSearching $PATTERN logs in $LOG_FILE" >> "$REPORT_FILE"
    grep -i "$PATTERN" "$LOG_FILE"  >> "$REPORT_FILE"

    echo -e "\nNumber of $PATTERN  logs found in$LOG_FILE"  >> "$REPORT_FILE"
    ERROR_COUNT=$(grep -c "$PATTERN" "$LOG_FILE")
    echo "$ERROR_COUNT"  >> "$REPORT_FILE"

    if [ "$ERROR_COUNT" -gt 10 ]; then
        echo -e "⚠ Action Required: too many $PATTERN issues in log file $LOG_FILE\nNumber of $PATTERN: $ERROR_COUNT"
    fi
    done
done
echo -e "\nLog analysis completed\nReport is saved in: $REPORT_FILE"