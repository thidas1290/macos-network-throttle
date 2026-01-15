# macOS Network Throttle

Automatically throttle your internet speed when connected to a specific WiFi router (identified by MAC address).

## Features
- 🔒 Auto-enable bandwidth limit on specific networks
- 🔓 Auto-disable when switching to other networks
- ⚡ Event-driven (triggers on network changes)
- 💾 Persistent across reboots

## Prerequisites

```bash
# Install the throttle tool
npm install -g @sitespeed.io/throttle
```

## Setup

1. **Clone/download this repo**

2. **Find your target router's MAC address:**
   ```bash
   ./throttle.sh status
   ```
   This shows your current router's MAC address.

3. **Configure the script:**
   Edit `throttle.sh` and set:
   ```bash
   TARGET_MAC="xx:xx:xx:xx:xx:xx"  # Your router's MAC
   SPEED_KBPS=5000                  # Speed limit (5000 = 5 Mbps)
   ```

4. **Set up passwordless sudo** (required for background operation):
   ```bash
   echo "$USER ALL=(ALL) NOPASSWD: $(which throttle), /sbin/dnctl" | sudo tee /etc/sudoers.d/throttle
   sudo chmod 440 /etc/sudoers.d/throttle
   ```

5. **Install the LaunchAgent:**
   ```bash
   ./throttle.sh install
   ```

## Usage

```bash
./throttle.sh on        # Enable throttle manually
./throttle.sh off       # Disable throttle manually
./throttle.sh status    # Show current network and throttle status
./throttle.sh install   # Install auto-throttle (runs on network change)
./throttle.sh uninstall # Remove auto-throttle
```

## How It Works

1. A LaunchAgent monitors `/Library/Preferences/SystemConfiguration` for network changes
2. When triggered, the script checks the current router's MAC address
3. If it matches `TARGET_MAC`, the throttle is enabled
4. If not, the throttle is disabled

## Logs

```bash
tail -f /tmp/network-throttle.log
```

## Uninstall

```bash
./throttle.sh uninstall
sudo rm /etc/sudoers.d/throttle
```

## License

MIT
