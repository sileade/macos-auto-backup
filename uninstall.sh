#!/bin/bash

# =============================================================================
# macOS Auto Backup - Uninstall Script
# =============================================================================

echo ""
echo "=============================================="
echo "  macOS Auto Backup - Uninstaller"
echo "=============================================="
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Find all backup-related LaunchAgents
echo -e "${BLUE}Finding installed backup agents...${NC}"
AGENTS=$(find ~/Library/LaunchAgents -maxdepth 1 -name "*com.autobackup*" -exec basename {} \; 2>/dev/null)

if [ -z "$AGENTS" ]; then
    echo -e "${YELLOW}No backup agents found.${NC}"
else
    echo "Found agents:"
    echo "$AGENTS" | while read agent; do
        echo "  - $agent"
    done
    echo ""
    
    read -p "Remove all backup agents? (y/n): " CONFIRM
    
    if [ "$CONFIRM" = "y" ]; then
        echo "$AGENTS" | while read agent; do
            launchctl unload ~/Library/LaunchAgents/"$agent" 2>/dev/null
            rm -f ~/Library/LaunchAgents/"$agent"
            echo -e "${GREEN}✓ Removed: $agent${NC}"
        done
    fi
fi

# Find backup scripts
echo ""
echo -e "${BLUE}Finding backup scripts...${NC}"
SCRIPTS=$(find ~/Scripts -maxdepth 1 -name "*backup_to_*" -exec basename {} \; 2>/dev/null)

if [ -z "$SCRIPTS" ]; then
    echo -e "${YELLOW}No backup scripts found.${NC}"
else
    echo "Found scripts:"
    echo "$SCRIPTS" | while read script; do
        echo "  - $script"
    done
    echo ""
    
    read -p "Remove all backup scripts? (y/n): " CONFIRM
    
    if [ "$CONFIRM" = "y" ]; then
        echo "$SCRIPTS" | while read script; do
            rm -f ~/Scripts/"$script"
            echo -e "${GREEN}✓ Removed: $script${NC}"
        done
    fi
fi

# Ask about logs
echo ""
read -p "Remove backup logs? (y/n): " REMOVE_LOGS

if [ "$REMOVE_LOGS" = "y" ]; then
    rm -f ~/Library/Logs/backup_*.log
    rm -f /tmp/com.autobackup.*.log
    echo -e "${GREEN}✓ Logs removed${NC}"
fi

echo ""
echo "=============================================="
echo -e "${GREEN}Uninstall complete!${NC}"
echo "=============================================="
echo ""
echo "Note: Your backups on external disks were NOT deleted."
echo ""
