#!/bin/bash

# WiFi Toggler - Installer
# Author: rheeger
# License: MIT

set -e  # Exit on error

# ============================================================================
# CONFIGURATION
# ============================================================================

SCRIPT_NAME="auto_wifi_toggle.sh"
PLIST_NAME="com.user.auto_wifi_toggle.plist"
INSTALL_PATH="/usr/local/bin/$SCRIPT_NAME"
PLIST_PATH="$HOME/Library/LaunchAgents/$PLIST_NAME"

# ============================================================================
# COLORS
# ============================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# ============================================================================
# FUNCTIONS
# ============================================================================

print_step() {
    echo -e "${BLUE}▶${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

detect_interfaces() {
    print_step "Detecting network interfaces..."
    
    # Detect Wi-Fi interface
    WIFI_IFACE=$(networksetup -listallhardwareports | awk '/Wi-Fi/{getline; print $2}')
    
    # Detect Ethernet interface (prefer USB LAN, then Ethernet Adapter)
    ETH_IFACE=$(networksetup -listallhardwareports | awk '/USB.*LAN/{getline; print $2}')
    if [ -z "$ETH_IFACE" ]; then
        ETH_IFACE=$(networksetup -listallhardwareports | awk '/Ethernet/{getline; print $2; exit}')
    fi
    
    if [ -z "$WIFI_IFACE" ]; then
        print_error "Could not detect Wi-Fi interface"
        exit 1
    fi
    
    if [ -z "$ETH_IFACE" ]; then
        print_error "Could not detect Ethernet interface"
        exit 1
    fi
    
    print_success "Wi-Fi interface: $WIFI_IFACE"
    print_success "Ethernet interface: $ETH_IFACE"
}

install_script() {
    print_step "Installing monitoring script..."
    
    # Create a temporary copy with updated interfaces
    TMP_SCRIPT=$(mktemp)
    sed -e "s/WIFI_IFACE=\".*\"/WIFI_IFACE=\"$WIFI_IFACE\"/" \
        -e "s/ETH_IFACE=\".*\"/ETH_IFACE=\"$ETH_IFACE\"/" \
        "src/$SCRIPT_NAME" > "$TMP_SCRIPT"
    
    # Install with sudo
    sudo cp "$TMP_SCRIPT" "$INSTALL_PATH"
    sudo chmod +x "$INSTALL_PATH"
    rm "$TMP_SCRIPT"
    
    print_success "Script installed to $INSTALL_PATH"
}

install_plist() {
    print_step "Installing LaunchAgent..."
    
    # Create LaunchAgents directory if it doesn't exist
    mkdir -p "$HOME/Library/LaunchAgents"
    
    # Copy plist
    cp "src/$PLIST_NAME" "$PLIST_PATH"
    
    print_success "LaunchAgent installed to $PLIST_PATH"
}

start_daemon() {
    print_step "Starting WiFi Toggler daemon..."
    
    # Unload first if already loaded
    if launchctl list | grep -q "auto_wifi_toggle"; then
        launchctl unload "$PLIST_PATH" 2>/dev/null || true
    fi
    
    # Load the daemon
    launchctl load "$PLIST_PATH"
    
    # Wait a moment for it to start
    sleep 2
    
    # Verify it's running
    if launchctl list | grep -q "auto_wifi_toggle"; then
        print_success "Daemon started successfully"
    else
        print_error "Failed to start daemon"
        exit 1
    fi
}

# ============================================================================
# MAIN INSTALLATION
# ============================================================================

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║      WiFi Toggler - Installation         ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Check if running from correct directory
if [ ! -f "src/$SCRIPT_NAME" ] || [ ! -f "src/$PLIST_NAME" ]; then
    print_error "Installation files not found. Please run from the project root directory."
    exit 1
fi

# Detect network interfaces
detect_interfaces

echo ""
read -p "Continue with installation? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_warning "Installation cancelled"
    exit 0
fi

echo ""

# Install components
install_script
install_plist
start_daemon

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║      Installation Complete! 🎉           ║"
echo "╚══════════════════════════════════════════╝"
echo ""
print_success "WiFi Toggler is now running"
print_success "It will start automatically at every login"
echo ""
echo "📋 Useful commands:"
echo ""
echo "  View logs:"
echo "    tail -f /tmp/wifi_toggle.log"
echo ""
echo "  Check status:"
echo "    launchctl list | grep auto_wifi_toggle"
echo ""
echo "  Uninstall:"
echo "    ./uninstall.sh"
echo ""

