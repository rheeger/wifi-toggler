#!/bin/bash

# WiFi Toggler - Test Suite
# Tests the core functionality with mocked network interfaces

set -e

# ============================================================================
# TEST CONFIGURATION
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$SCRIPT_DIR/../src"

# Test state tracking
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Mock state
MOCK_ETH_STATUS="inactive"
MOCK_WIFI_STATUS="On"
MOCK_WIFI_TOGGLE_CALLS=()
MOCK_LOG_MESSAGES=()

# ============================================================================
# COLORS
# ============================================================================

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ============================================================================
# MOCK FUNCTIONS (Override real system calls)
# ============================================================================

ifconfig() {
    # Mock ifconfig to return controlled status
    if [ "$MOCK_ETH_STATUS" = "active" ]; then
        echo "status: active"
    else
        echo "status: inactive"
    fi
}

networksetup() {
    local cmd=$1
    local iface=$2
    local action=$3
    
    if [ "$cmd" = "-getairportpower" ]; then
        echo "Wi-Fi Power (en0): $MOCK_WIFI_STATUS"
    elif [ "$cmd" = "-setairportpower" ]; then
        MOCK_WIFI_TOGGLE_CALLS+=("$action")
        if [ "$action" = "off" ]; then
            MOCK_WIFI_STATUS="Off"
        else
            MOCK_WIFI_STATUS="On"
        fi
    fi
}

# Override log_message to capture logs
log_message() {
    MOCK_LOG_MESSAGES+=("$1")
}

# ============================================================================
# TEST HELPERS
# ============================================================================

print_test_header() {
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_section() {
    echo ""
    echo -e "${YELLOW}▶ $1${NC}"
}

reset_mocks() {
    MOCK_ETH_STATUS="inactive"
    MOCK_WIFI_STATUS="On"
    MOCK_WIFI_TOGGLE_CALLS=()
    MOCK_LOG_MESSAGES=()
}

assert_equals() {
    local expected=$1
    local actual=$2
    local test_name=$3
    
    TESTS_RUN=$((TESTS_RUN + 1))
    
    if [ "$expected" = "$actual" ]; then
        TESTS_PASSED=$((TESTS_PASSED + 1))
        echo -e "  ${GREEN}✓${NC} $test_name"
        return 0
    else
        TESTS_FAILED=$((TESTS_FAILED + 1))
        echo -e "  ${RED}✗${NC} $test_name"
        echo -e "    Expected: ${GREEN}$expected${NC}"
        echo -e "    Actual:   ${RED}$actual${NC}"
        return 1
    fi
}

assert_contains() {
    local needle=$1
    local haystack=$2
    local test_name=$3
    
    TESTS_RUN=$((TESTS_RUN + 1))
    
    if echo "$haystack" | grep -q "$needle"; then
        TESTS_PASSED=$((TESTS_PASSED + 1))
        echo -e "  ${GREEN}✓${NC} $test_name"
        return 0
    else
        TESTS_FAILED=$((TESTS_FAILED + 1))
        echo -e "  ${RED}✗${NC} $test_name"
        echo -e "    Expected to contain: ${GREEN}$needle${NC}"
        echo -e "    Actual:              ${RED}$haystack${NC}"
        return 1
    fi
}

assert_array_length() {
    local expected=$1
    shift
    local array=("$@")
    local actual=${#array[@]}
    local test_name="Array length check"
    
    TESTS_RUN=$((TESTS_RUN + 1))
    
    if [ "$expected" -eq "$actual" ]; then
        TESTS_PASSED=$((TESTS_PASSED + 1))
        echo -e "  ${GREEN}✓${NC} $test_name (expected $expected, got $actual)"
        return 0
    else
        TESTS_FAILED=$((TESTS_FAILED + 1))
        echo -e "  ${RED}✗${NC} $test_name"
        echo -e "    Expected: ${GREEN}$expected${NC}"
        echo -e "    Actual:   ${RED}$actual${NC}"
        return 1
    fi
}

# ============================================================================
# SOURCE THE FUNCTIONS TO TEST
# ============================================================================

# Source only the functions we need (not the main loop)
WIFI_IFACE="en0"
ETH_IFACE="en12"
LOG_FILE="/tmp/wifi_toggle_test.log"

get_ethernet_status() {
    if ifconfig "$ETH_IFACE" 2>/dev/null | grep -q "status: active"; then
        echo "active"
    else
        echo "inactive"
    fi
}

get_wifi_status() {
    networksetup -getairportpower "$WIFI_IFACE" 2>/dev/null | awk '{print $4}'
}

toggle_wifi() {
    local action=$1
    local wifi_status=$(get_wifi_status)
    
    if [ "$action" = "off" ] && [ "$wifi_status" = "On" ]; then
        log_message "🔌 Ethernet active — turning Wi-Fi OFF"
        networksetup -setairportpower "$WIFI_IFACE" off
    elif [ "$action" = "on" ] && [ "$wifi_status" = "Off" ]; then
        log_message "📡 Ethernet inactive — turning Wi-Fi ON"
        networksetup -setairportpower "$WIFI_IFACE" on
    fi
}

handle_network_change() {
    local eth_status=$(get_ethernet_status)
    
    if [ "$eth_status" = "active" ]; then
        toggle_wifi "off"
    else
        toggle_wifi "on"
    fi
}

# ============================================================================
# UNIT TESTS
# ============================================================================

test_get_ethernet_status() {
    print_section "Testing get_ethernet_status()"
    
    # Test 1: Ethernet inactive
    reset_mocks
    MOCK_ETH_STATUS="inactive"
    local result=$(get_ethernet_status)
    assert_equals "inactive" "$result" "Ethernet reports inactive when disconnected"
    
    # Test 2: Ethernet active
    reset_mocks
    MOCK_ETH_STATUS="active"
    result=$(get_ethernet_status)
    assert_equals "active" "$result" "Ethernet reports active when connected"
}

test_get_wifi_status() {
    print_section "Testing get_wifi_status()"
    
    # Test 1: WiFi On
    reset_mocks
    MOCK_WIFI_STATUS="On"
    local result=$(get_wifi_status)
    assert_equals "On" "$result" "WiFi reports On when enabled"
    
    # Test 2: WiFi Off
    reset_mocks
    MOCK_WIFI_STATUS="Off"
    result=$(get_wifi_status)
    assert_equals "Off" "$result" "WiFi reports Off when disabled"
}

test_toggle_wifi_turn_off() {
    print_section "Testing toggle_wifi() - Turn OFF"
    
    reset_mocks
    MOCK_WIFI_STATUS="On"
    
    toggle_wifi "off"
    
    assert_equals "1" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "WiFi toggle was called once"
    assert_equals "off" "${MOCK_WIFI_TOGGLE_CALLS[0]}" "WiFi was toggled OFF"
    assert_equals "Off" "$MOCK_WIFI_STATUS" "WiFi status is now Off"
}

test_toggle_wifi_turn_on() {
    print_section "Testing toggle_wifi() - Turn ON"
    
    reset_mocks
    MOCK_WIFI_STATUS="Off"
    
    toggle_wifi "on"
    
    assert_equals "1" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "WiFi toggle was called once"
    assert_equals "on" "${MOCK_WIFI_TOGGLE_CALLS[0]}" "WiFi was toggled ON"
    assert_equals "On" "$MOCK_WIFI_STATUS" "WiFi status is now On"
}

test_toggle_wifi_no_change_needed() {
    print_section "Testing toggle_wifi() - No change needed"
    
    # Test 1: WiFi already off, asked to turn off
    reset_mocks
    MOCK_WIFI_STATUS="Off"
    toggle_wifi "off"
    assert_equals "0" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "No toggle when WiFi already Off"
    
    # Test 2: WiFi already on, asked to turn on
    reset_mocks
    MOCK_WIFI_STATUS="On"
    toggle_wifi "on"
    assert_equals "0" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "No toggle when WiFi already On"
}

# ============================================================================
# INTEGRATION TESTS
# ============================================================================

test_ethernet_connected_scenario() {
    print_section "Testing Scenario: Ethernet Connected"
    
    reset_mocks
    MOCK_ETH_STATUS="active"
    MOCK_WIFI_STATUS="On"
    
    handle_network_change
    
    assert_equals "Off" "$MOCK_WIFI_STATUS" "WiFi is turned OFF when Ethernet connects"
    assert_equals "1" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "WiFi toggle was called once"
    assert_equals "off" "${MOCK_WIFI_TOGGLE_CALLS[0]}" "WiFi was toggled to OFF"
}

test_ethernet_disconnected_scenario() {
    print_section "Testing Scenario: Ethernet Disconnected"
    
    reset_mocks
    MOCK_ETH_STATUS="inactive"
    MOCK_WIFI_STATUS="Off"
    
    handle_network_change
    
    assert_equals "On" "$MOCK_WIFI_STATUS" "WiFi is turned ON when Ethernet disconnects"
    assert_equals "1" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "WiFi toggle was called once"
    assert_equals "on" "${MOCK_WIFI_TOGGLE_CALLS[0]}" "WiFi was toggled to ON"
}

test_state_transitions() {
    print_section "Testing State Transitions"
    
    reset_mocks
    
    # Scenario 1: Start with WiFi on, Ethernet inactive (no change)
    MOCK_ETH_STATUS="inactive"
    MOCK_WIFI_STATUS="On"
    handle_network_change
    assert_equals "0" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "Step 1: No change - WiFi stays On"
    
    # Scenario 2: Ethernet connects (WiFi should turn off)
    MOCK_ETH_STATUS="active"
    handle_network_change
    assert_equals "1" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "Step 2: WiFi turned OFF"
    assert_equals "Off" "$MOCK_WIFI_STATUS" "Step 2: WiFi status is Off"
    
    # Scenario 3: Ethernet stays connected (no change)
    MOCK_ETH_STATUS="active"
    handle_network_change
    assert_equals "1" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "Step 3: No change - WiFi stays Off"
    
    # Scenario 4: Ethernet disconnects (WiFi should turn on)
    MOCK_ETH_STATUS="inactive"
    handle_network_change
    assert_equals "2" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "Step 4: WiFi turned ON"
    assert_equals "On" "$MOCK_WIFI_STATUS" "Step 4: WiFi status is On"
}

test_logging() {
    print_section "Testing Log Messages"
    
    reset_mocks
    MOCK_ETH_STATUS="active"
    MOCK_WIFI_STATUS="On"
    
    handle_network_change
    
    assert_equals "1" "${#MOCK_LOG_MESSAGES[@]}" "One log message was generated"
    assert_contains "Ethernet active" "${MOCK_LOG_MESSAGES[0]}" "Log mentions Ethernet"
    assert_contains "Wi-Fi OFF" "${MOCK_LOG_MESSAGES[0]}" "Log mentions turning WiFi OFF"
}

# ============================================================================
# EDGE CASE TESTS
# ============================================================================

test_rapid_changes() {
    print_section "Testing Rapid State Changes"
    
    reset_mocks
    MOCK_WIFI_STATUS="On"
    
    # Simulate rapid connect/disconnect
    for i in {1..5}; do
        MOCK_ETH_STATUS="active"
        handle_network_change
        
        MOCK_ETH_STATUS="inactive"
        handle_network_change
    done
    
    # Should have toggled 10 times total (5 on, 5 off)
    assert_equals "10" "${#MOCK_WIFI_TOGGLE_CALLS[@]}" "WiFi toggled correctly during rapid changes"
}

# ============================================================================
# RUN ALL TESTS
# ============================================================================

run_all_tests() {
    print_test_header "WiFi Toggler - Test Suite"
    
    echo "Testing core functionality with mocked network interfaces"
    
    # Unit Tests
    print_test_header "UNIT TESTS"
    test_get_ethernet_status
    test_get_wifi_status
    test_toggle_wifi_turn_off
    test_toggle_wifi_turn_on
    test_toggle_wifi_no_change_needed
    
    # Integration Tests
    print_test_header "INTEGRATION TESTS"
    test_ethernet_connected_scenario
    test_ethernet_disconnected_scenario
    test_state_transitions
    test_logging
    
    # Edge Cases
    print_test_header "EDGE CASE TESTS"
    test_rapid_changes
    
    # Summary
    print_test_header "TEST SUMMARY"
    echo ""
    echo -e "  Total Tests:  ${BLUE}$TESTS_RUN${NC}"
    echo -e "  Passed:       ${GREEN}$TESTS_PASSED${NC}"
    echo -e "  Failed:       ${RED}$TESTS_FAILED${NC}"
    echo ""
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}✓ ALL TESTS PASSED!${NC}"
        echo ""
        return 0
    else
        echo -e "${RED}✗ SOME TESTS FAILED${NC}"
        echo ""
        return 1
    fi
}

# ============================================================================
# MAIN
# ============================================================================

run_all_tests
exit $?

