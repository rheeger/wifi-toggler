#!/bin/bash

# WiFi Toggler - Network Event Simulator
# Simulates real network state changes to demonstrate the daemon's behavior

set -e

# ============================================================================
# CONFIGURATION
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="/tmp/wifi_toggle_simulation.log"
STATE_FILE="/tmp/wifi_toggle_sim_state"

# ============================================================================
# COLORS
# ============================================================================

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color

# ============================================================================
# STATE TRACKING
# ============================================================================

# Initialize state
echo "inactive" > "$STATE_FILE.eth"
echo "On" > "$STATE_FILE.wifi"

get_sim_eth_status() {
    cat "$STATE_FILE.eth" 2>/dev/null || echo "inactive"
}

get_sim_wifi_status() {
    cat "$STATE_FILE.wifi" 2>/dev/null || echo "On"
}

set_sim_eth_status() {
    echo "$1" > "$STATE_FILE.eth"
}

set_sim_wifi_status() {
    echo "$1" > "$STATE_FILE.wifi"
}

# ============================================================================
# SIMULATION FUNCTIONS
# ============================================================================

log_sim() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "$timestamp - $1" | tee -a "$LOG_FILE"
}

show_status() {
    local eth_status=$(get_sim_eth_status)
    local wifi_status=$(get_sim_wifi_status)
    
    echo ""
    echo -e "${CYAN}┌────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${NC}  Current Network Status           ${CYAN}│${NC}"
    echo -e "${CYAN}├────────────────────────────────────┤${NC}"
    
    if [ "$eth_status" = "active" ]; then
        echo -e "${CYAN}│${NC}  Ethernet: ${GREEN}●${NC} Connected           ${CYAN}│${NC}"
    else
        echo -e "${CYAN}│${NC}  Ethernet: ${RED}○${NC} Disconnected        ${CYAN}│${NC}"
    fi
    
    if [ "$wifi_status" = "On" ]; then
        echo -e "${CYAN}│${NC}  Wi-Fi:    ${GREEN}●${NC} Enabled             ${CYAN}│${NC}"
    else
        echo -e "${CYAN}│${NC}  Wi-Fi:    ${RED}○${NC} Disabled            ${CYAN}│${NC}"
    fi
    
    echo -e "${CYAN}└────────────────────────────────────┘${NC}"
    echo ""
}

simulate_event() {
    local event_type=$1
    local description=$2
    
    echo -e "${MAGENTA}━━━ EVENT: $description ━━━${NC}"
    
    case "$event_type" in
        "eth_connect")
            set_sim_eth_status "active"
            log_sim "🔌 Ethernet cable connected"
            
            # WiFi should turn off
            local wifi_status=$(get_sim_wifi_status)
            if [ "$wifi_status" = "On" ]; then
                set_sim_wifi_status "Off"
                log_sim "📡 Wi-Fi turned OFF (Ethernet active)"
                echo -e "${YELLOW}  → WiFi disabled automatically${NC}"
            else
                echo -e "${YELLOW}  → WiFi already disabled${NC}"
            fi
            ;;
            
        "eth_disconnect")
            set_sim_eth_status "inactive"
            log_sim "🔌 Ethernet cable disconnected"
            
            # WiFi should turn on
            local wifi_status=$(get_sim_wifi_status)
            if [ "$wifi_status" = "Off" ]; then
                set_sim_wifi_status "On"
                log_sim "📡 Wi-Fi turned ON (Ethernet inactive)"
                echo -e "${YELLOW}  → WiFi enabled automatically${NC}"
            else
                echo -e "${YELLOW}  → WiFi already enabled${NC}"
            fi
            ;;
            
        *)
            echo "Unknown event type: $event_type"
            return 1
            ;;
    esac
    
    show_status
}

# ============================================================================
# DEMO SCENARIOS
# ============================================================================

run_demo() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  WiFi Toggler - Network Event Simulation         ${BLUE}║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "This demo simulates real network events and shows"
    echo "how the WiFi Toggler daemon responds."
    echo ""
    
    # Clean start
    rm -f "$LOG_FILE" "$STATE_FILE.eth" "$STATE_FILE.wifi"
    
    echo -e "${CYAN}Initial State:${NC}"
    show_status
    
    sleep 2
    
    # Scenario 1: Plug in Ethernet
    simulate_event "eth_connect" "User plugs in Ethernet cable"
    sleep 2
    
    # Scenario 2: Unplug Ethernet
    simulate_event "eth_disconnect" "User unplugs Ethernet cable"
    sleep 2
    
    # Scenario 3: Plug in again
    simulate_event "eth_connect" "User plugs Ethernet back in"
    sleep 2
    
    # Scenario 4: Multiple disconnects/connects (testing idempotency)
    simulate_event "eth_connect" "Ethernet still connected (no change)"
    sleep 1
    
    simulate_event "eth_disconnect" "User working remotely"
    sleep 2
    
    # Final status
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}  Simulation Complete!${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo "Final state:"
    show_status
    
    echo "Full log saved to: $LOG_FILE"
    echo ""
}

interactive_mode() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  WiFi Toggler - Interactive Simulation           ${BLUE}║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    show_status
    
    while true; do
        echo ""
        echo -e "${CYAN}Actions:${NC}"
        echo "  [c] Connect Ethernet"
        echo "  [d] Disconnect Ethernet"
        echo "  [s] Show current status"
        echo "  [l] Show log"
        echo "  [q] Quit"
        echo ""
        read -p "Choose action: " -n 1 -r
        echo ""
        
        case $REPLY in
            c|C)
                simulate_event "eth_connect" "Manual: Connect Ethernet"
                ;;
            d|D)
                simulate_event "eth_disconnect" "Manual: Disconnect Ethernet"
                ;;
            s|S)
                show_status
                ;;
            l|L)
                echo ""
                echo -e "${CYAN}━━━ Recent Log Entries ━━━${NC}"
                tail -n 10 "$LOG_FILE" 2>/dev/null || echo "No logs yet"
                echo ""
                ;;
            q|Q)
                echo ""
                echo "Goodbye!"
                echo ""
                break
                ;;
            *)
                echo "Invalid choice"
                ;;
        esac
    done
}

# ============================================================================
# MAIN
# ============================================================================

cleanup() {
    rm -f "$STATE_FILE.eth" "$STATE_FILE.wifi"
}

trap cleanup EXIT

if [ "$1" = "--interactive" ] || [ "$1" = "-i" ]; then
    interactive_mode
else
    run_demo
fi

