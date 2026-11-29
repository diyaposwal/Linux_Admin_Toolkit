#!/bin/bash
# process_monitor.sh - Process, service and disk analysis
# Usage: ./process_monitor.sh {processes|search|service|disk|report}

REPORT_DIR="reports"
DEMO_DIR="sample_data"
DISK_THRESHOLD=80
mkdir -p "$REPORT_DIR"

top_five() {
    echo "--- Top 5 processes by CPU ---"
    ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 6
    echo
    echo "--- Top 5 processes by Memory ---"
    ps -eo pid,user,comm,%cpu,%mem --sort=-%mem | head -n 6
}

list_processes() {
    echo "--- Running processes (first 15) ---"
    ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 16
    echo
    top_five
}

search_process() {
    local pname="$1"
    if [ -z "$pname" ]; then
        read -rp "Enter process name to search: " pname
    fi
    if [ -z "$pname" ]; then
        echo "Error: process name cannot be empty."
        return 1
    fi
    local result
    result=$(ps -eo pid,user,comm,%cpu,%mem | awk -v n="$pname" 'NR>1 && index(tolower($3), tolower(n)) {print}')
    if [ -z "$result" ]; then
        echo "Process '$pname' -> NOT FOUND"
        return 1
    fi
    echo "Process '$pname' -> FOUND"
    echo "PID USER COMMAND %CPU %MEM"
    echo "$result"
}

check_service() {
    local svc="$1"
    if [ -z "$svc" ]; then
        read -rp "Enter service name (e.g. ssh, cron): " svc
    fi
    if [ -z "$svc" ]; then
        echo "Error: service name cannot be empty."
        return 1
    fi
    if command -v systemctl >/dev/null 2>&1 && [ -d /run/systemd/system ]; then
        if ! systemctl list-unit-files "${svc}.service" 2>/dev/null | grep -q "${svc}.service"; then
            echo "Service '$svc' -> NOT AVAILABLE (not installed)"
            return 1
        fi
        case "$(systemctl is-active "$svc" 2>/dev/null)" in
            active)   echo "Service '$svc' -> ACTIVE" ;;
            inactive) echo "Service '$svc' -> INACTIVE" ;;
            failed)   echo "Service '$svc' -> FAILED" ;;
            *)        echo "Service '$svc' -> UNKNOWN state" ;;
        esac
    else
        echo "Note: systemd not available here; using process-based check."
        if pgrep -x "$svc" >/dev/null 2>&1; then
            echo "Service '$svc' -> ACTIVE (process running)"
        else
            echo "Service '$svc' -> NOT RUNNING / NOT AVAILABLE"
        fi
    fi
}

disk_analysis() {
    local dir="$1"
    local fs total used avail pct pct_num
    read -r fs total used avail pct < <(df -hP / | awk 'NR==2 {print $1, $2, $3, $4, $5}')
    pct_num=${pct%\%}
    echo "--- Disk utilization (/) ---"
    echo "Filesystem : $fs"
    echo "Total      : $total"
    echo "Used       : $used"
    echo "Free       : $avail"
    echo "Used %     : $pct"
    if [ "$pct_num" -ge "$DISK_THRESHOLD" ]; then
        echo "WARNING: Disk usage ${pct_num}% crossed threshold ${DISK_THRESHOLD}%"
    else
        echo "Status     : OK (threshold ${DISK_THRESHOLD}%)"
    fi
    echo
    if [ -z "$dir" ]; then
        read -rp "Directory to analyze [$DEMO_DIR]: " dir
        dir=${dir:-$DEMO_DIR}
    fi
    if [ ! -d "$dir" ]; then
        echo "Error: directory '$dir' does not exist."
        return 1
    fi
    echo "--- Largest directories in '$dir' ---"
    du -h "$dir" 2>/dev/null | sort -rh | head -n 5
    echo
    echo "--- Largest files in '$dir' ---"
    find "$dir" -type f -exec du -h {} + 2>/dev/null | sort -rh | head -n 5
}

generate_report() {
    local report="$REPORT_DIR/system_analysis_$(date +%Y%m%d_%H%M%S).txt"
    {
        echo "===== SYSTEM ANALYSIS REPORT ====="
        echo "Generated : $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Hostname  : $(hostname)"
        echo
        top_five
        echo
        echo "--- Service status ---"
        check_service ssh
        check_service cron
        echo
        disk_analysis "$DEMO_DIR"
        echo "=================================="
    } | tee "$report"
    echo "Report saved to: $report"
}

case "$1" in
    processes) list_processes ;;
    search)    search_process "$2" ;;
    service)   check_service "$2" ;;
    disk)      disk_analysis "$2" ;;
    report)    generate_report ;;
    *)         echo "Usage: ./process_monitor.sh {processes|search|service|disk|report}" ;;
esac
