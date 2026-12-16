#!/bin/bash

# =============================================================================
# macOS Auto Backup - Quick Install Script
# =============================================================================

echo ""
echo "=============================================="
echo "  macOS Auto Backup - Installer"
echo "=============================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Ask for backup type
echo -e "${BLUE}Select backup type:${NC}"
echo "1) Full backup (creates dated folders, keeps history)"
echo "2) Incremental backup (syncs only changes, saves space)"
echo ""
read -p "Enter choice (1 or 2): " BACKUP_TYPE

if [ "$BACKUP_TYPE" != "1" ] && [ "$BACKUP_TYPE" != "2" ]; then
    echo -e "${RED}Invalid choice. Exiting.${NC}"
    exit 1
fi

# Ask for disk name
echo ""
echo -e "${BLUE}Available disks:${NC}"
for vol in /Volumes/*; do
    disk=$(basename "$vol")
    [ "$disk" = "Macintosh HD" ] && continue
    echo "  - $disk"
done
echo ""
read -p "Enter your external disk name: " DISK_NAME

if [ -z "$DISK_NAME" ]; then
    echo -e "${RED}Disk name cannot be empty. Exiting.${NC}"
    exit 1
fi

# Verify disk exists
if [ ! -d "/Volumes/$DISK_NAME" ]; then
    echo -e "${YELLOW}Warning: Disk '$DISK_NAME' is not currently connected.${NC}"
    read -p "Continue anyway? (y/n): " CONTINUE
    if [ "$CONTINUE" != "y" ]; then
        exit 1
    fi
fi

# Create Scripts directory
echo ""
echo -e "${BLUE}Creating Scripts directory...${NC}"
mkdir -p ~/Scripts

# Copy appropriate script
if [ "$BACKUP_TYPE" = "1" ]; then
    SCRIPT_SOURCE="$SCRIPT_DIR/scripts/full-backup/backup.sh"
    SCRIPT_NAME="backup_to_${DISK_NAME}.sh"
else
    SCRIPT_SOURCE="$SCRIPT_DIR/scripts/incremental-backup/backup.sh"
    SCRIPT_NAME="backup_to_${DISK_NAME}.sh"
fi

# Copy and configure script
cp "$SCRIPT_SOURCE" ~/Scripts/"$SCRIPT_NAME"
chmod +x ~/Scripts/"$SCRIPT_NAME"

# Update disk name in script
sed -i '' "s/EXTERNAL_DISK_NAME=\"YourDiskName\"/EXTERNAL_DISK_NAME=\"$DISK_NAME\"/" ~/Scripts/"$SCRIPT_NAME"

echo -e "${GREEN}✓ Script installed: ~/Scripts/$SCRIPT_NAME${NC}"

# Create and configure plist
PLIST_NAME="com.autobackup.${DISK_NAME}.plist"
PLIST_DEST=~/Library/LaunchAgents/"$PLIST_NAME"

cp "$SCRIPT_DIR/launchd/com.autobackup.DISKNAME.plist" "$PLIST_DEST"

# Update plist with actual values
sed -i '' "s/DISKNAME/$DISK_NAME/g" "$PLIST_DEST"
sed -i '' "s|/Users/YOUR_USERNAME/Scripts/backup.sh|$HOME/Scripts/$SCRIPT_NAME|g" "$PLIST_DEST"
sed -i '' "s/YOUR_DISK_NAME/$DISK_NAME/g" "$PLIST_DEST"

echo -e "${GREEN}✓ LaunchAgent installed: $PLIST_DEST${NC}"

# Load the agent
launchctl load "$PLIST_DEST" 2>/dev/null

# Verify
if launchctl list | grep -q "com.autobackup.$DISK_NAME"; then
    echo -e "${GREEN}✓ LaunchAgent loaded successfully${NC}"
else
    echo -e "${YELLOW}⚠ LaunchAgent may need manual loading${NC}"
fi

echo ""
echo "=============================================="
echo -e "${GREEN}Installation complete!${NC}"
echo "=============================================="
echo ""
echo "Backup will run automatically when '$DISK_NAME' is connected."
echo ""
echo "To test manually, run:"
echo -e "${BLUE}  ~/Scripts/$SCRIPT_NAME${NC}"
echo ""
echo "To check logs:"
echo -e "${BLUE}  cat ~/Library/Logs/backup_*.log${NC}"
echo ""

# Reminder about Full Disk Access
echo -e "${YELLOW}IMPORTANT:${NC} Grant Full Disk Access to Terminal:"
echo "  System Preferences → Privacy & Security → Full Disk Access"
echo "  Add: /Applications/Utilities/Terminal.app"
echo ""
