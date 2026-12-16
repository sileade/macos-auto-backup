#!/bin/bash

# =============================================================================
# macOS Auto Backup Script - Incremental Backup Version
# Copies only new and modified files to a single backup folder
# 
# GitHub: https://github.com/YOUR_USERNAME/macos-auto-backup
# License: MIT
# =============================================================================

# =============================================================================
# CONFIGURATION - EDIT THESE VALUES
# =============================================================================

# Name of your external disk (as shown in Finder)
EXTERNAL_DISK_NAME="YourDiskName"

# Backup folder name on the external disk
# Tip: Include username to separate backups from different Macs
BACKUP_FOLDER="MacBackup_$(whoami)"

# Folders to backup (default macOS paths)
SOURCE_DOCUMENTS="$HOME/Documents"
SOURCE_DOWNLOADS="$HOME/Downloads"

# Enable logging (true/false)
ENABLE_LOGGING=true

# Log file path
LOG_FILE="$HOME/Library/Logs/backup_incremental.log"

# =============================================================================
# DO NOT EDIT BELOW THIS LINE
# =============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_message() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    
    if [ "$ENABLE_LOGGING" = true ]; then
        echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
    fi
    
    case $level in
        "INFO") echo -e "${BLUE}[INFO]${NC} $message" ;;
        "SUCCESS") echo -e "${GREEN}[SUCCESS]${NC} $message" ;;
        "WARNING") echo -e "${YELLOW}[WARNING]${NC} $message" ;;
        "ERROR") echo -e "${RED}[ERROR]${NC} $message" ;;
    esac
}

send_notification() {
    osascript -e "display notification \"$2\" with title \"$1\""
}

check_external_disk() {
    EXTERNAL_DISK_PATH="/Volumes/$EXTERNAL_DISK_NAME"
    
    if [ -d "$EXTERNAL_DISK_PATH" ]; then
        log_message "INFO" "External disk '$EXTERNAL_DISK_NAME' found"
        return 0
    else
        log_message "ERROR" "External disk '$EXTERNAL_DISK_NAME' not found!"
        log_message "INFO" "Available disks:"
        ls /Volumes/ 2>/dev/null | while read disk; do
            log_message "INFO" "  - $disk"
        done
        return 1
    fi
}

create_backup_structure() {
    BACKUP_BASE="$EXTERNAL_DISK_PATH/$BACKUP_FOLDER"
    
    mkdir -p "$BACKUP_BASE/Documents"
    mkdir -p "$BACKUP_BASE/Downloads"
    
    log_message "INFO" "Backup folder: $BACKUP_BASE"
}

perform_incremental_backup() {
    local source="$1"
    local dest="$2"
    local name="$3"
    
    if [ ! -d "$source" ]; then
        log_message "WARNING" "Folder '$source' does not exist, skipping..."
        return 1
    fi
    
    log_message "INFO" "Incremental backup of '$name'..."
    
    # rsync flags for incremental backup:
    # -a: archive mode (preserves permissions, dates, etc.)
    # -v: verbose output
    # -h: human-readable sizes
    # --update: skip files that are newer on the receiver
    # --progress: show progress
    
    rsync -avh --update --progress \
        --exclude=".DS_Store" \
        --exclude=".Spotlight-V100" \
        --exclude=".Trashes" \
        --exclude="*.tmp" \
        --exclude=".fseventsd" \
        --exclude=".TemporaryItems" \
        "$source/" "$dest/" 2>&1 | tail -20
    
    local rsync_status=${PIPESTATUS[0]}
    
    if [ $rsync_status -eq 0 ]; then
        log_message "SUCCESS" "Backup of '$name' completed"
        return 0
    else
        log_message "ERROR" "Error backing up '$name' (code: $rsync_status)"
        return 1
    fi
}

update_backup_info() {
    local info_file="$BACKUP_BASE/last_backup.txt"
    
    cat > "$info_file" << EOF
Last Backup: $(date "+%Y-%m-%d %H:%M:%S")
Computer: $(hostname)
User: $(whoami)
macOS Version: $(sw_vers -productVersion 2>/dev/null || echo "N/A")
Disk: $EXTERNAL_DISK_NAME

Backed up folders:
- Documents: $SOURCE_DOCUMENTS
- Downloads: $SOURCE_DOWNLOADS
EOF
    
    log_message "INFO" "Backup info updated"
}

main() {
    echo ""
    echo "=============================================="
    echo "  macOS AUTO BACKUP - INCREMENTAL"
    echo "  $(date "+%Y-%m-%d %H:%M:%S")"
    echo "=============================================="
    
    log_message "INFO" "Starting incremental backup..."
    send_notification "Backup Started" "Syncing to '$EXTERNAL_DISK_NAME'..."
    
    if ! check_external_disk; then
        send_notification "Backup Error" "Disk '$EXTERNAL_DISK_NAME' not found!"
        exit 1
    fi
    
    create_backup_structure
    
    local errors=0
    local start_time
    start_time=$(date +%s)
    
    perform_incremental_backup "$SOURCE_DOCUMENTS" "$BACKUP_BASE/Documents" "Documents" || ((errors++))
    perform_incremental_backup "$SOURCE_DOWNLOADS" "$BACKUP_BASE/Downloads" "Downloads" || ((errors++))
    
    update_backup_info
    
    local end_time
    
    end_time=$(date +%s)
    local duration
    duration=$((end_time - start_time))
    local backup_size
    backup_size=$(du -sh "$BACKUP_BASE" 2>/dev/null | cut -f1)
    
    echo ""
    echo "=============================================="
    
    if [ $errors -eq 0 ]; then
        log_message "SUCCESS" "Backup completed in ${duration}s. Total size: $backup_size"
        send_notification "Backup Complete" "Synced in ${duration}s. Size: $backup_size"
    else
        log_message "WARNING" "Backup completed with $errors errors"
        send_notification "Backup Warning" "Completed with errors. Check logs."
    fi
    
    echo "=============================================="
    
    exit $errors
}

main "$@"
