# WiFi Toggler - Test Suite

This directory contains comprehensive tests and simulations for the WiFi Toggler daemon.

## Test Files

### 1. `test_wifi_toggler.sh` - Automated Test Suite

Comprehensive unit and integration tests with mocked network interfaces.

**Run tests:**
```bash
./test/test_wifi_toggler.sh
```

**What it tests:**
- ✅ Ethernet status detection
- ✅ WiFi status detection
- ✅ WiFi toggling logic (on/off)
- ✅ Idempotency (no unnecessary toggles)
- ✅ State transitions (connect → disconnect → connect)
- ✅ Logging functionality
- ✅ Edge cases (rapid state changes)

**Example output:**
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  UNIT TESTS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

▶ Testing get_ethernet_status()
  ✓ Ethernet reports inactive when disconnected
  ✓ Ethernet reports active when connected

▶ Testing get_wifi_status()
  ✓ WiFi reports On when enabled
  ✓ WiFi reports Off when disabled

...

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  TEST SUMMARY
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Total Tests:  18
  Passed:       18
  Failed:       0

✓ ALL TESTS PASSED!
```

### 2. `simulate_network_events.sh` - Network Event Simulator

Visual demonstration of how the daemon responds to network events.

**Run automated demo:**
```bash
./test/simulate_network_events.sh
```

**Run interactive mode:**
```bash
./test/simulate_network_events.sh --interactive
```

**What it demonstrates:**
- 🔌 Ethernet connection/disconnection
- 📡 Automatic WiFi enable/disable
- 📊 Visual status display
- 📝 Event logging

**Example output:**
```
┌────────────────────────────────────┐
│  Current Network Status           │
├────────────────────────────────────┤
│  Ethernet: ● Connected           │
│  Wi-Fi:    ○ Disabled            │
└────────────────────────────────────┘

━━━ EVENT: User unplugs Ethernet cable ━━━
  → WiFi enabled automatically

┌────────────────────────────────────┐
│  Current Network Status           │
├────────────────────────────────────┤
│  Ethernet: ○ Disconnected        │
│  Wi-Fi:    ● Enabled             │
└────────────────────────────────────┘
```

## Test Coverage

### Unit Tests (Individual Functions)

| Function | Tests | Coverage |
|----------|-------|----------|
| `get_ethernet_status()` | 2 | Active/Inactive states |
| `get_wifi_status()` | 2 | On/Off states |
| `toggle_wifi()` | 4 | On, Off, No-op cases |
| `handle_network_change()` | 3 | All state transitions |

### Integration Tests (Real Scenarios)

| Scenario | Description |
|----------|-------------|
| Ethernet Connected | WiFi turns off when Ethernet connects |
| Ethernet Disconnected | WiFi turns on when Ethernet disconnects |
| State Transitions | Full cycle: disconnect → connect → disconnect |
| Logging | Correct log messages generated |
| Rapid Changes | Handles rapid connect/disconnect cycles |

### Edge Cases

- ✅ Idempotency (calling toggle when already in correct state)
- ✅ Rapid state changes (stress test)
- ✅ No unnecessary network calls

## How Tests Work

### Mocking Strategy

Tests use **function overrides** to mock system calls:

```bash
# Mock ifconfig to return controlled status
ifconfig() {
    if [ "$MOCK_ETH_STATUS" = "active" ]; then
        echo "status: active"
    else
        echo "status: inactive"
    fi
}

# Mock networksetup to track calls
networksetup() {
    if [ "$cmd" = "-setairportpower" ]; then
        MOCK_WIFI_TOGGLE_CALLS+=("$action")
    fi
}
```

As a result, this creates complete isolation from real network interfaces—tests run safely without affecting your actual WiFi/Ethernet.

### Assertion Framework

Simple but effective assertion helpers:

```bash
assert_equals "expected" "actual" "Test description"
assert_contains "substring" "full_string" "Test description"
assert_array_length 5 "${array[@]}"
```

## Running Tests

### Quick Test (All automated tests)
```bash
cd /Users/rheeger/Code/rheeger/wifi-toggler
./test/test_wifi_toggler.sh
```

### Visual Demo (Automated scenario)
```bash
./test/simulate_network_events.sh
```

### Interactive Demo
```bash
./test/simulate_network_events.sh --interactive

# Then use:
# [c] Connect Ethernet
# [d] Disconnect Ethernet
# [s] Show status
# [l] Show log
# [q] Quit
```

### CI/CD Integration

Add to your CI pipeline:

```yaml
# Example GitHub Actions
- name: Run WiFi Toggler Tests
  run: |
    chmod +x test/test_wifi_toggler.sh
    ./test/test_wifi_toggler.sh
```

## Test Development

### Adding New Tests

1. **Unit test** for a new function:

```bash
test_my_new_function() {
    print_section "Testing my_new_function()"
    
    reset_mocks
    # Set up mock state
    
    local result=$(my_new_function)
    
    assert_equals "expected" "$result" "Description"
}
```

2. **Integration test** for a scenario:

```bash
test_my_scenario() {
    print_section "Testing Scenario: My Scenario"
    
    reset_mocks
    MOCK_ETH_STATUS="active"
    
    handle_network_change
    
    assert_equals "Off" "$MOCK_WIFI_STATUS" "WiFi behaves correctly"
}
```

3. **Add to test runner:**

```bash
run_all_tests() {
    # ... existing tests ...
    test_my_new_function
    test_my_scenario
}
```

## Troubleshooting Tests

### Tests fail with "command not found"

Make sure the test file is executable:
```bash
chmod +x test/test_wifi_toggler.sh
```

### Mock state persists between tests

Call `reset_mocks()` at the start of each test:
```bash
test_my_test() {
    reset_mocks  # ← Always start clean
    # ... test code ...
}
```

### Simulation doesn't show colors

Some terminals don't support ANSI colors. Tests still work, just less pretty.

## Test Philosophy

**Fast**: Tests run in <1 second (no real network operations)

**Isolated**: Mocks prevent any actual WiFi/Ethernet changes

**Comprehensive**: Cover happy path, edge cases, and failure modes

**Readable**: Clear test names and descriptive assertions

**Maintainable**: Simple bash, no external dependencies

---

**Questions or issues?** Open an issue at https://github.com/rheeger/wifi-toggler

