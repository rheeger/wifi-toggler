#!/bin/bash

# WiFi Toggler - Uninstaller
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

stop_daemon() {
    print_step "Stopping WiFi Toggler daemon..."
    
    if launchctl list | grep -q "auto_wifi_toggle"; then
        launchctl unload "$PLIST_PATH" 2>/dev/null || true
        print_success "Daemon stopped"
    else
        print_warning "Daemon was not running"
    fi
}

remove_files() {
    print_step "Removing installation files..."
    
    # Remove LaunchAgent
    if [ -f "$PLIST_PATH" ]; then
        rm "$PLIST_PATH"
        print_success "Removed $PLIST_PATH"
    else
        print_warning "LaunchAgent not found"
    fi
    
    # Remove script
    if [ -f "$INSTALL_PATH" ]; then
        sudo rm "$INSTALL_PATH"
        print_success "Removed $INSTALL_PATH"
    else
        print_warning "Script not found"
    fi
    
    # Remove log files
    LOG_FILES=("/tmp/wifi_toggle.log" "/tmp/wifi_toggle.out" "/tmp/wifi_toggle.err")
    for log_file in "${LOG_FILES[@]}"; do
        if [ -f "$log_file" ]; then
            rm "$log_file"
            print_success "Removed $log_file"
        fi
    done
}

# ============================================================================
# MAIN UNINSTALLATION
# ============================================================================

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║      WiFi Toggler - Uninstallation       ║"
echo "╚══════════════════════════════════════════╝"
echo ""

read -p "Are you sure you want to uninstall WiFi Toggler? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_warning "Uninstallation cancelled"
    exit 0
fi

echo ""

# Uninstall components
stop_daemon
remove_files

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║      Uninstallation Complete             ║"
echo "╚══════════════════════════════════════════╝"
echo ""
print_success "WiFi Toggler has been removed from your system"
echo ""

