#!/bin/bash
# monitor.sh - Live system monitoring dashboard

CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80

get_cpu_usage() {
    # /proc/stat se do readings leke utilization nikalte hain
    read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
    sleep 1
    read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat
    local idle1=$((i1 + w1)) idle2=$((i2 + w2))
    local total1=$((u1 + n1 + s1 + i1 + w1 + q1 + sq1 + st1))
    local total2=$((u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2))
    local dt=$((total2 - total1)) di=$((idle2 - idle1))
    if [ "$dt" -le 0 ]; then
        echo 0
    else
        echo $(( (100 * (dt - di)) / dt ))
    fi
}

show_dashboard() {
    local cpu mem_total mem_used mem_avail mem_pct
    local disk_total disk_used disk_avail disk_pct
    local warnings=0

    cpu=$(get_cpu_usage)

    read -r mem_total mem_used mem_avail < <(free -m | awk '/^Mem:/ {print $2, $3, $7}')
    mem_pct=$(( (mem_total - mem_avail) * 100 / mem_total ))

    read -r disk_total disk_used disk_avail disk_pct < <(df -hP / | awk 'NR==2 {print $2, $3, $4, $5}')
    disk_pct=${disk_pct%\%}

    echo "========== LINUX SYSTEM MONITOR =========="
    echo "Time          : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Hostname      : $(hostname)"
    echo "Kernel        : $(uname -sr)"
    echo "Uptime        : $(uptime -p)"
    echo "Load Average  : $(cut -d' ' -f1-3 /proc/loadavg) (1, 5, 15 min)"
    echo "------------------------------------------"
    echo "CPU Usage     : ${cpu}%"
    echo "Memory        : Total ${mem_total}MB | Used ${mem_used}MB | Available ${mem_avail}MB (${mem_pct}% in use)"
    echo "Disk (/)      : Total ${disk_total} | Used ${disk_used} | Available ${disk_avail} (${disk_pct}% used)"
    echo "------------------------------------------"

    if [ "$cpu" -ge "$CPU_THRESHOLD" ]; then
        echo "WARNING: CPU usage ${cpu}% crossed threshold ${CPU_THRESHOLD}%"; warnings=1
    fi
    if [ "$mem_pct" -ge "$MEM_THRESHOLD" ]; then
        echo "WARNING: Memory usage ${mem_pct}% crossed threshold ${MEM_THRESHOLD}%"; warnings=1
    fi
    if [ "$disk_pct" -ge "$DISK_THRESHOLD" ]; then
        echo "WARNING: Disk usage ${disk_pct}% crossed threshold ${DISK_THRESHOLD}%"; warnings=1
    fi

    if [ "$warnings" -eq 0 ]; then
        echo "Overall Status: NORMAL"
    else
        echo "Overall Status: WARNING"
    fi
    echo "=========================================="
}

show_dashboard
