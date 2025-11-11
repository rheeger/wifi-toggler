#!/bin/bash

# WiFi Toggler - Automatic Wi-Fi management based on Ethernet connection
# Author: rheeger
# License: MIT

# ============================================================================
# CONFIGURATION
# ============================================================================

# Network interfaces (update these to match your system)
WIFI_IFACE="en0"
ETH_IFACE="en12"

# How often to check connection status (in seconds)
CHECK_INTERVAL=5

# Log file location
LOG_FILE="/tmp/wifi_toggle.log"

# ============================================================================
# FUNCTIONS
# ============================================================================

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

get_ethernet_status() {
    # Check if Ethernet interface shows "status: active"
    if ifconfig "$ETH_IFACE" 2>/dev/null | grep -q "status: active"; then
        echo "active"
    else
        echo "inactive"
    fi
}

get_wifi_status() {
    # Get Wi-Fi power status (On or Off)
    networksetup -getairportpower "$WIFI_IFACE" 2>/dev/null | awk '{print $4}'
}

toggle_wifi() {
    local action=$1  # "on" or "off"
    local wifi_status=$(get_wifi_status)
    
    if [ "$action" = "off" ] && [ "$wifi_status" = "On" ]; then
        log_message "🔌 Ethernet active — turning Wi-Fi OFF"
        networksetup -setairportpower "$WIFI_IFACE" off
    elif [ "$action" = "on" ] && [ "$wifi_status" = "Off" ]; then
        log_message "📡 Ethernet inactive — turning Wi-Fi ON"
        networksetup -setairportpower "$WIFI_IFACE" on
    fi
}

# ============================================================================
# MAIN LOOP
# ============================================================================

log_message "🚀 WiFi Toggler daemon started (Wi-Fi: $WIFI_IFACE, Ethernet: $ETH_IFACE)"

while true; do
    eth_status=$(get_ethernet_status)
    
    if [ "$eth_status" = "active" ]; then
        # Ethernet is connected — ensure Wi-Fi is off
        toggle_wifi "off"
    else
        # Ethernet is disconnected — ensure Wi-Fi is on
        toggle_wifi "on"
    fi
    
    sleep "$CHECK_INTERVAL"
done

