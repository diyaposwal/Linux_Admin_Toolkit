#!/bin/bash
# log_analyzer.sh - Analyze a log file for errors and warnings

REPORT_DIR="reports"
mkdir -p "$REPORT_DIR"

read -rp "Enter log file path [sample_data/sample_log.txt]: " log_file
log_file=${log_file:-sample_data/sample_log.txt}

if [ ! -f "$log_file" ]; then
    echo "Error: '$log_file' does not exist."
    exit 1
fi
if [ ! -r "$log_file" ]; then
    echo "Error: '$log_file' is not readable."
    exit 1
fi

total=$(wc -l < "$log_file")
errors=$(grep -ci "error" "$log_file")
warnings=$(grep -ci "warning" "$log_file")
report="$REPORT_DIR/log_report_$(date +%Y%m%d_%H%M%S).txt"

{
    echo "===== LOG ANALYSIS REPORT ====="
    echo "Generated  : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Log file   : $log_file"
    echo "Total lines: $total"
    echo "Errors     : $errors"
    echo "Warnings   : $warnings"
    echo "------------------------------"
    if [ "$errors" -eq 0 ] && [ "$warnings" -eq 0 ]; then
        echo "No error or warning entries found."
    else
        echo "Most recent matching entries (last 5):"
        grep -iE "error|warning" "$log_file" | tail -n 5
    fi
    echo "=============================="
} | tee "$report"

echo "Report saved to: $report"
