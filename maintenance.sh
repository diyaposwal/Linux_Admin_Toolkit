#!/bin/bash
# maintenance.sh - Safe automated maintenance (demo folders only)
# Usage: ./maintenance.sh {setup|scan|cleanup|archive|all|auto}

cd "$(dirname "$0")" || exit 1

DEMO_TMP="sample_data/demo_tmp"
REVIEW_DIR="sample_data/review"
LOG_DIR="logs"
ARCHIVE_DIR="logs/archive"
REPORT_DIR="reports"
AGE_DAYS=7
REPORT_FILE="$REPORT_DIR/maintenance_$(date +%Y%m%d_%H%M%S).txt"
mkdir -p "$REPORT_DIR" "$LOG_DIR" "$ARCHIVE_DIR"

log_task() {
    if [ ! -f "$REPORT_FILE" ]; then
        {
            echo "===== MAINTENANCE REPORT ====="
            echo "Generated: $(date '+%Y-%m-%d %H:%M:%S')"
            echo "------------------------------"
        } > "$REPORT_FILE"
    fi
    echo "[$(date '+%H:%M:%S')] $1 : $2" >> "$REPORT_FILE"
}

setup_demo() {
    mkdir -p "$DEMO_TMP"
    for i in 1 2 3 4; do
        echo "old temp data $i" > "$DEMO_TMP/old_temp_$i.tmp"
        touch -d "10 days ago" "$DEMO_TMP/old_temp_$i.tmp"
    done
    echo "fresh temp data" > "$DEMO_TMP/new_temp.tmp"
    for i in 1 2; do
        echo "old demo log $i" > "$LOG_DIR/old_demo_$i.log"
        touch -d "10 days ago" "$LOG_DIR/old_demo_$i.log"
    done
    echo "Demo data created: 4 old + 1 new temp files, 2 old demo logs."
    log_task "Setup demo data" "SUCCESS"
}

scan_temp() {
    if [ ! -d "$DEMO_TMP" ]; then
        echo "Error: '$DEMO_TMP' not found. Run: ./maintenance.sh setup"
        log_task "Scan temp folder" "FAILED (folder missing)"
        return 1
    fi
    mapfile -t eligible < <(find "$DEMO_TMP" -type f -mtime +"$AGE_DAYS")
    echo "--- DRY RUN: files older than $AGE_DAYS days in $DEMO_TMP ---"
    if [ "${#eligible[@]}" -eq 0 ]; then
        echo "No eligible files found."
        log_task "Scan temp folder (dry run)" "SUCCESS (0 eligible)"
        return 0
    fi
    printf '%s\n' "${eligible[@]}"
    echo "Eligible files: ${#eligible[@]} (nothing has been changed)"
    log_task "Scan temp folder (dry run)" "SUCCESS (${#eligible[@]} eligible)"
}

cleanup_temp() {
    scan_temp || return 1
    [ "${#eligible[@]}" -eq 0 ] && return 0
    read -rp "Move these ${#eligible[@]} files to '$REVIEW_DIR'? (y/n): " answer
    if [ "$answer" != "y" ] && [ "$answer" != "Y" ]; then
        echo "Cleanup cancelled. No files were moved."
        log_task "Cleanup temp files" "CANCELLED by user"
        return 0
    fi
    mkdir -p "$REVIEW_DIR"
    local moved=0
    for f in "${eligible[@]}"; do
        if mv -n -- "$f" "$REVIEW_DIR/"; then
            moved=$((moved + 1))
        fi
    done
    echo "Moved $moved file(s) to $REVIEW_DIR"
    log_task "Cleanup temp files" "SUCCESS ($moved moved to review folder)"
}

archive_logs() {
    mapfile -t old_logs < <(find "$LOG_DIR" -maxdepth 1 -type f -name "*.log" ! -name "activity.log" -mtime +"$AGE_DAYS")
    if [ "${#old_logs[@]}" -eq 0 ]; then
        echo "No old log files to archive."
        log_task "Archive old logs" "SUCCESS (nothing to archive)"
        return 0
    fi
    local archive="$ARCHIVE_DIR/logs_$(date +%Y%m%d_%H%M%S).tar.gz"
    if tar -czf "$archive" "${old_logs[@]}" 2>/dev/null; then
        rm -f -- "${old_logs[@]}"
        echo "Archived ${#old_logs[@]} log(s) into $archive"
        log_task "Archive old logs" "SUCCESS (${#old_logs[@]} files -> $archive)"
    else
        echo "Error: archive creation failed. Original logs kept."
        log_task "Archive old logs" "FAILED"
        return 1
    fi
}

case "$1" in
    setup)   setup_demo ;;
    scan)    scan_temp ;;
    cleanup) cleanup_temp ;;
    archive) archive_logs ;;
    all)     scan_temp; cleanup_temp; archive_logs ;;
    auto)    scan_temp; archive_logs ;;
    *)       echo "Usage: ./maintenance.sh {setup|scan|cleanup|archive|all|auto}"; exit 1 ;;
esac

[ -f "$REPORT_FILE" ] && echo "Report saved to: $REPORT_FILE"
