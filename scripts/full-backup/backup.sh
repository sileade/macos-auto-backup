#!/bin/bash

# =============================================================================
# macOS Auto Backup Script - Full Backup Version
# Creates dated backup folders with complete copies each time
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
BACKUP_FOLDER="MacBackup"

# Folders to backup (default macOS paths)
SOURCE_DOCUMENTS="$HOME/Documents"
SOURCE_DOWNLOADS="$HOME/Downloads"

# Days to keep old backups (0 = keep all)
RETENTION_DAYS=30

# Enable logging (true/false)
ENABLE_LOGGING=true

# Log file path
LOG_FILE="$HOME/Library/Logs/backup_script.log"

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
    BACKUP_DATE=$(date "+%Y-%m-%d_%H-%M-%S")
    BACKUP_DEST="$BACKUP_BASE/$BACKUP_DATE"
    
    mkdir -p "$BACKUP_BASE"
    mkdir -p "$BACKUP_DEST/Documents"
    mkdir -p "$BACKUP_DEST/Downloads"
    
    log_message "INFO" "Backup folder created: $BACKUP_DEST"
}

perform_backup() {
    local source="$1"
    local dest="$2"
    local name="$3"
    
    if [ ! -d "$source" ]; then
        log_message "WARNING" "Folder '$source' does not exist, skipping..."
        return 1
    fi
    
    log_message "INFO" "Backing up '$name'..."
    
    rsync -avh --progress \
        --exclude=".DS_Store" \
        --exclude=".Spotlight-V100" \
        --exclude=".Trashes" \
        --exclude="*.tmp" \
        --exclude=".fseventsd" \
        --exclude=".TemporaryItems" \
        "$source/" "$dest/" 2>&1 | tail -10
    
    if [ ${PIPESTATUS[0]} -eq 0 ]; then
        log_message "SUCCESS" "Backup of '$name' completed"
        return 0
    else
        log_message "ERROR" "Error backing up '$name'"
        return 1
    fi
}

cleanup_old_backups() {
    if [ "$RETENTION_DAYS" -eq 0 ]; then
        log_message "INFO" "Cleanup disabled"
        return
    fi
    
    log_message "INFO" "Removing backups older than $RETENTION_DAYS days..."
    find "$BACKUP_BASE" -maxdepth 1 -type d -mtime +$RETENTION_DAYS -exec rm -rf {} \; 2>/dev/null
    log_message "SUCCESS" "Cleanup completed"
}

create_backup_info() {
    cat > "$BACKUP_DEST/backup_info.txt" << EOF
Backup Date: $(date "+%Y-%m-%d %H:%M:%S")
Computer: $(hostname)
User: $(whoami)
macOS Version: $(sw_vers -productVersion 2>/dev/null || echo "N/A")
Disk: $EXTERNAL_DISK_NAME
Backup Path: $BACKUP_DEST

Backed up folders:
- Documents: $SOURCE_DOCUMENTS
- Downloads: $SOURCE_DOWNLOADS
EOF
}

main() {
    echo ""
    echo "=============================================="
    echo "  macOS AUTO BACKUP - FULL"
    echo "  $(date "+%Y-%m-%d %H:%M:%S")"
    echo "=============================================="
    
    log_message "INFO" "Starting full backup..."
    send_notification "Backup Started" "Backing up to '$EXTERNAL_DISK_NAME'..."
    
    if ! check_external_disk; then
        send_notification "Backup Error" "Disk '$EXTERNAL_DISK_NAME' not found!"
        exit 1
    fi
    
    create_backup_structure
    
    local errors=0
    local start_time
    start_time=$(date +%s)
    
    perform_backup "$SOURCE_DOCUMENTS" "$BACKUP_DEST/Documents" "Documents" || ((errors++))
    perform_backup "$SOURCE_DOWNLOADS" "$BACKUP_DEST/Downloads" "Downloads" || ((errors++))
    
    create_backup_info
    cleanup_old_backups
    
    local end_time
    
    end_time=$(date +%s)
    local duration
    duration=$((end_time - start_time))
    local backup_size
    backup_size=$(du -sh "$BACKUP_DEST" 2>/dev/null | cut -f1)
    
    echo ""
    echo "=============================================="
    
    if [ $errors -eq 0 ]; then
        log_message "SUCCESS" "Backup completed in ${duration}s. Size: $backup_size"
        send_notification "Backup Complete" "Completed in ${duration}s. Size: $backup_size"
    else
        log_message "WARNING" "Backup completed with $errors errors"
        send_notification "Backup Warning" "Completed with errors. Check logs."
    fi
    
    echo "=============================================="
    
    exit $errors
}

main "$@"
