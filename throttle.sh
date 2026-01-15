#!/bin/bash
# Simple Network Throttle for macOS
# Automatically throttles bandwidth when connected to a specific WiFi router
# Uses sitespeed.io/throttle (npm install -g @sitespeed.io/throttle)

# ============ CONFIGURATION ============
# Set your target router's MAC address (run: ./throttle.sh status to find it)
TARGET_MAC="xx:xx:xx:xx:xx:xx"

# Speed limit in Kbit/s (e.g., 5000 = 5 Mbps, 12000 = 12 Mbps)
SPEED_KBPS=5000

# Path to throttle command (run: which throttle)
THROTTLE_CMD="/opt/homebrew/bin/throttle"
# =======================================

LOG="/tmp/network-throttle.log"

get_router_mac() {
    gateway=$(route -n get default 2>/dev/null | grep gateway | awk '{print $2}')
    [ -z "$gateway" ] && return
    arp -n "$gateway" 2>/dev/null | awk '{print $4}' | tr '[:upper:]' '[:lower:]'
}

case "$1" in
    on|enable)
        echo "🔒 Enabling ${SPEED_KBPS}Kbps throttle..."
        sudo "$THROTTLE_CMD" --up $SPEED_KBPS --down $SPEED_KBPS
        ;;
    off|disable|stop)
        echo "🔓 Disabling throttle..."
        sudo "$THROTTLE_CMD" --stop
        ;;
    status)
        echo "=== Network Throttle Status ==="
        current=$(get_router_mac)
        echo "Current router MAC: $current"
        echo "Target router MAC:  $TARGET_MAC"
        echo ""
        echo "Dummynet pipes:"
        sudo dnctl list 2>/dev/null || echo "  (none)"
        ;;
    auto)
        current=$(get_router_mac)
        if [ "$current" = "$TARGET_MAC" ]; then
            echo "$(date): Target network - enabling" >> "$LOG"
            sudo -n "$THROTTLE_CMD" --up $SPEED_KBPS --down $SPEED_KBPS >> "$LOG" 2>&1
        else
            echo "$(date): Other network ($current) - disabling" >> "$LOG"
            sudo -n "$THROTTLE_CMD" --stop >> "$LOG" 2>&1
        fi
        ;;
    install)
        SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
        PLIST_SRC="$SCRIPT_DIR/com.user.network-throttle.plist"
        PLIST_DEST="$HOME/Library/LaunchAgents/com.user.network-throttle.plist"
        
        # Generate plist with correct path
        mkdir -p "$HOME/Library/LaunchAgents"
        sed "s|__SCRIPT_PATH__|$SCRIPT_DIR/throttle.sh|g" "$PLIST_SRC" > "$PLIST_DEST"
        
        launchctl unload "$PLIST_DEST" 2>/dev/null
        launchctl load "$PLIST_DEST"
        echo "✅ Installed! Logs: $LOG"
        echo "   Run './throttle.sh status' to verify your TARGET_MAC is correct"
        ;;
    uninstall)
        DEST="$HOME/Library/LaunchAgents/com.user.network-throttle.plist"
        launchctl unload "$DEST" 2>/dev/null
        rm -f "$DEST"
        sudo "$THROTTLE_CMD" --stop 2>/dev/null
        echo "✅ Uninstalled"
        ;;
    *)
        echo "Usage: $0 {on|off|status|auto|install|uninstall}"
        echo ""
        echo "Commands:"
        echo "  on        - Enable throttle manually"
        echo "  off       - Disable throttle manually"
        echo "  status    - Show current network and throttle status"
        echo "  auto      - Auto-enable if on target network (used by LaunchAgent)"
        echo "  install   - Install LaunchAgent for automatic throttling"
        echo "  uninstall - Remove LaunchAgent and disable throttle"
        ;;
esac
