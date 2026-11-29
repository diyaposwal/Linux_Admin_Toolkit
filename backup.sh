#!/bin/bash
# backup.sh - File backup and restoration

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$BASE_DIR/backups"
RESTORE_DIR="$BASE_DIR/restored"
LOG_FILE="$BASE_DIR/logs/activity.log"
mkdir -p "$BACKUP_DIR" "$RESTORE_DIR" "$BASE_DIR/logs"

log_activity() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1 | $2" >> "$LOG_FILE"
}

do_backup() {
    read -rp "Enter source directory: " source_dir
    if [ ! -d "$source_dir" ]; then
        echo "Error: '$source_dir' does not exist."
        log_activity "BACKUP" "FAILED (source missing)"
        return 1
    fi
    if [ ! -r "$source_dir" ]; then
        echo "Error: '$source_dir' is not readable."
        log_activity "BACKUP" "FAILED (not readable)"
        return 1
    fi
    read -rp "Backup destination [$BACKUP_DIR]: " dest_dir
    dest_dir="${dest_dir:-$BACKUP_DIR}"
    mkdir -p "$dest_dir"

    name="$(basename "$source_dir")"
    archive="$dest_dir/${name}_$(date +%Y%m%d_%H%M%S).tar.gz"

    if tar -czf "$archive" -C "$(dirname "$source_dir")" "$name"; then
        echo "Backup file : $(basename "$archive")"
        echo "Destination : $dest_dir"
        echo "Created at  : $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Status      : SUCCESS"
        log_activity "BACKUP" "SUCCESS ($archive)"
    else
        rm -f "$archive"
        echo "Status      : FAILED"
        log_activity "BACKUP" "FAILED (tar error)"
        return 1
    fi
}

do_restore() {
    mapfile -t archives < <(ls -1 "$BACKUP_DIR"/*.tar.gz 2>/dev/null)
    if [ ${#archives[@]} -eq 0 ]; then
        echo "No backups found."
        log_activity "RESTORE" "FAILED (no backups)"
        return 1
    fi
    echo "Available backups:"
    for i in "${!archives[@]}"; do
        echo "  $((i+1)). $(basename "${archives[$i]}")"
    done
    read -rp "Choose backup number: " choice
    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#archives[@]}" ]; then
        echo "Error: invalid choice."
        log_activity "RESTORE" "FAILED (invalid choice)"
        return 1
    fi
    archive="${archives[$((choice-1))]}"

    if ! tar -tzf "$archive" > /dev/null 2>&1; then
        echo "Error: archive is invalid or corrupted."
        log_activity "RESTORE" "FAILED (invalid archive)"
        return 1
    fi

    target="$RESTORE_DIR/$(basename "$archive" .tar.gz)"
    if [ -e "$target" ]; then
        echo "Error: '$target' already exists. Not overwriting."
        log_activity "RESTORE" "FAILED (target exists)"
        return 1
    fi
    mkdir -p "$target"
    tar -xzf "$archive" -C "$target"
    count=$(find "$target" -type f | wc -l)
    echo "Backup verified; $count files restored to $target"
    ls -R "$target"
    log_activity "RESTORE" "SUCCESS ($count files to $target)"
}

case "$1" in
    backup)  do_backup ;;
    restore) do_restore ;;
    *) echo "Usage: ./backup.sh {backup|restore}" ;;
esac
