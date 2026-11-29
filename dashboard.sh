#!/bin/bash
# dashboard.sh - Linux Administration Toolkit (main menu)

cd "$(dirname "$0")" || exit 1
mkdir -p reports logs

pause() { read -rp "Press Enter to return to the menu..." _; }

run_script() {
    local script="$1"; shift
    if [ ! -x "$script" ]; then
        echo "Error: $script not found or not executable."
        return 1
    fi
    "./$script" "$@"
    local rc=$?
    if [ "$rc" -eq 0 ]; then
        echo "[OK] Task completed."
    else
        echo "[!] Task ended with exit code $rc."
    fi
}

show_menu() {
    echo "========== LINUX ADMINISTRATION TOOLKIT =========="
    echo " 1. File Backup"
    echo " 2. File Restoration"
    echo " 3. System Monitoring Dashboard"
    echo " 4. Log File Analysis"
    echo " 5. Process and Service Monitoring"
    echo " 6. Disk Utilization Analysis"
    echo " 7. Automated System Maintenance"
    echo " 8. Generate Complete System Report"
    echo " 9. View Saved Reports and Logs"
    echo "10. Exit"
    echo "=================================================="
}

process_menu() {
    echo "  a) List processes and top 5"
    echo "  b) Search a process"
    echo "  c) Check a service"
    read -rp "Choose [a-c]: " sub
    case "$sub" in
        a) run_script process_monitor.sh processes ;;
        b) run_script process_monitor.sh search ;;
        c) run_script process_monitor.sh service ;;
        *) echo "Invalid sub-choice '$sub'." ;;
    esac
}

maintenance_menu() {
    echo "  a) Create demo data (setup)"
    echo "  b) Scan temp folder (dry run)"
    echo "  c) Cleanup (asks confirmation)"
    echo "  d) Archive old logs"
    echo "  e) Run all tasks"
    read -rp "Choose [a-e]: " sub
    case "$sub" in
        a) run_script maintenance.sh setup ;;
        b) run_script maintenance.sh scan ;;
        c) run_script maintenance.sh cleanup ;;
        d) run_script maintenance.sh archive ;;
        e) run_script maintenance.sh all ;;
        *) echo "Invalid sub-choice '$sub'." ;;
    esac
}

full_report() {
    local out="reports/complete_report_$(date +%Y%m%d_%H%M%S).txt"
    {
        echo "===== COMPLETE SYSTEM REPORT ====="
        echo "Generated: $(date '+%Y-%m-%d %H:%M:%S')"
        echo
        ./monitor.sh
        echo
        echo | ./log_analyzer.sh
        echo
        ./process_monitor.sh report
    } > "$out" 2>&1
    cat "$out"
    echo
    echo "[OK] Complete report saved to: $out"
}

view_reports() {
    echo "--- Latest reports ---"
    ls -t reports/ 2>/dev/null | head -n 10
    echo "--- Logs ---"
    ls logs/ 2>/dev/null
    echo
    read -rp "Enter a file name to open (or press Enter to skip): " f
    [ -z "$f" ] && return 0
    if [ -f "reports/$f" ]; then
        cat "reports/$f"
    elif [ -f "logs/$f" ]; then
        cat "logs/$f"
    else
        echo "File '$f' not found in reports/ or logs/."
    fi
}

while true; do
    clear
    show_menu
    read -rp "Enter your choice: " choice || exit 0
    echo
    case "$choice" in
        1)  run_script backup.sh backup ;;
        2)  run_script backup.sh restore ;;
        3)  run_script monitor.sh ;;
        4)  run_script log_analyzer.sh ;;
        5)  process_menu ;;
        6)  run_script process_monitor.sh disk ;;
        7)  maintenance_menu ;;
        8)  full_report ;;
        9)  view_reports ;;
        10) echo "Exiting toolkit. Goodbye!"; exit 0 ;;
        *)  echo "Invalid choice '$choice'. Please enter a number from 1 to 10." ;;
    esac
    echo
    pause
done
