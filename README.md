# WiFi Toggler

A lightweight macOS daemon that automatically manages Wi-Fi based on Ethernet connection status.

## What It Does

- **Automatically disables Wi-Fi** when Ethernet is connected
- **Re-enables Wi-Fi** when Ethernet disconnects
- **Runs continuously** as a LaunchAgent (no manual intervention needed)
- **Starts automatically** at login

As a result, this creates a seamless network experience—you'll always use the faster, more reliable Ethernet connection when available, but maintain connectivity when unplugged.

## Features

- ✅ Set-and-forget installation
- ✅ Lightweight background process
- ✅ Configurable check interval
- ✅ Comprehensive logging
- ✅ Safe uninstall process

## Quick Install

```bash
./install.sh
```

The installer will:
1. Detect your network interfaces automatically
2. Create the monitoring script at `/usr/local/bin/auto_wifi_toggle.sh`
3. Install the LaunchAgent at `~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist`
4. Start the daemon immediately
5. Configure it to run at every login

## Manual Installation

If you prefer to install manually or customize settings:

### 1. Identify Your Interfaces

```bash
networksetup -listallhardwareports
```

Note your Wi-Fi and Ethernet device names (e.g., `en0` and `en12`).

### 2. Create the Script

```bash
sudo cp src/auto_wifi_toggle.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/auto_wifi_toggle.sh
```

Edit the script to match your interfaces:

```bash
sudo nano /usr/local/bin/auto_wifi_toggle.sh
```

### 3. Install the LaunchAgent

```bash
cp src/com.user.auto_wifi_toggle.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist
```

## Configuration

Edit `/usr/local/bin/auto_wifi_toggle.sh` to customize:

```bash
WIFI_IFACE="en0"        # Your Wi-Fi interface
ETH_IFACE="en12"        # Your Ethernet interface
CHECK_INTERVAL=5        # Seconds between checks
```

After editing, restart the daemon:

```bash
launchctl unload ~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist
launchctl load ~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist
```

## Monitoring

### Check Status

```bash
launchctl list | grep auto_wifi_toggle
```

### View Logs

```bash
# Activity log
tail -f /tmp/wifi_toggle.log

# Standard output
tail -f /tmp/wifi_toggle.out

# Errors (if any)
tail -f /tmp/wifi_toggle.err
```

## Uninstall

```bash
./uninstall.sh
```

Or manually:

```bash
launchctl unload ~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist
rm ~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist
sudo rm /usr/local/bin/auto_wifi_toggle.sh
rm /tmp/wifi_toggle.log /tmp/wifi_toggle.out /tmp/wifi_toggle.err
```

## How It Works

1. **LaunchAgent** (`com.user.auto_wifi_toggle.plist`) starts the daemon at login
2. **Monitoring Script** (`auto_wifi_toggle.sh`) runs in an infinite loop
3. Every `CHECK_INTERVAL` seconds, it:
   - Checks if Ethernet interface is `active`
   - If Ethernet is active and Wi-Fi is on → turns Wi-Fi **off**
   - If Ethernet is inactive and Wi-Fi is off → turns Wi-Fi **on**
4. All state changes are logged to `/tmp/wifi_toggle.log`

## Testing

The project includes a comprehensive test suite with 28 automated tests:

```bash
# Run all tests (unit + integration + edge cases)
./test/test_wifi_toggler.sh

# Visual demo of behavior
./test/simulate_network_events.sh

# Interactive simulation
./test/simulate_network_events.sh --interactive
```

**Test coverage includes:**
- ✅ All core functions (ethernet/wifi status, toggling)
- ✅ Integration scenarios (connect/disconnect cycles)
- ✅ Edge cases (rapid changes, idempotency)
- ✅ Logging validation

See [test/README.md](test/README.md) for detailed test documentation.

## Requirements

- macOS 10.10+
- Administrator privileges (for initial installation)

## Troubleshooting

### Daemon not starting

```bash
# Check if loaded
launchctl list | grep auto_wifi_toggle

# Manually load
launchctl load ~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist
```

### Wi-Fi not toggling

1. Verify your interface names:
   ```bash
   networksetup -listallhardwareports
   ```

2. Check the script configuration:
   ```bash
   sudo nano /usr/local/bin/auto_wifi_toggle.sh
   ```

3. Review error logs:
   ```bash
   tail -f /tmp/wifi_toggle.err
   ```

### Permission issues

The script needs to run `networksetup`, which requires admin privileges. If you see permission errors:

```bash
# Ensure script is executable
sudo chmod +x /usr/local/bin/auto_wifi_toggle.sh

# Restart the daemon
launchctl unload ~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist
launchctl load ~/Library/LaunchAgents/com.user.auto_wifi_toggle.plist
```

## License

MIT

## Contributing

Pull requests welcome! Please ensure:
- Scripts are POSIX-compliant where possible
- Documentation is updated
- Changes are tested on macOS

---

**Author**: rheeger  
**Repository**: https://github.com/rheeger/wifi-toggler

