# MiniDSP Daemon - Complete Usage Guide

## Overview

The MiniDSP daemon (`minidspd`) provides a REST API and TCP server for controlling MiniDSP devices over the network. This guide covers installation, configuration, and usage.

## Table of Contents

1. [Installation](#installation)
2. [Configuration](#configuration)
3. [Starting the Daemon](#starting-the-daemon)
4. [REST API Usage](#rest-api-usage)
5. [TCP Protocol Usage](#tcp-protocol-usage)
6. [Examples](#examples)
7. [Troubleshooting](#troubleshooting)

## Installation

### Option 1: Flox Environment (Recommended)

```bash
# Install flox: https://flox.dev/docs/getting-started/install
flox init
flox activate

# Clone and build
git clone https://github.com/mrene/minidsp-rs.git
cd minidsp-rs
cargo build --release -p minidsp-daemon
```

### Option 2: Direct Installation

```bash
# Install Rust toolchain first: https://rustup.rs/
git clone https://github.com/mrene/minidsp-rs.git
cd minidsp-rs
cargo build --release -p minidsp-daemon
```

## Configuration

Create a configuration file (e.g., `config.toml`):

```toml
[http_server]
bind_address = "0.0.0.0:5380"  # Network-accessible HTTP server
allowed_origins = "*"            # CORS for web clients

[[tcp_server]]
bind_address = "0.0.0.0:5333"  # TCP server for official apps

# Optional: Advertise for discovery by mobile apps
# [tcp_server.advertise]
# ip = "192.168.1.100"
# name = "Living Room MiniDSP"

# Optional: Static device configuration
# [[static_device]]
# url = "usb://vid_2752_pid_0011"
```

### Configuration Options

| Setting | Description | Default |
|---------|-------------|---------|
| `http_server.bind_address` | HTTP REST API bind address | `0.0.0.0:5380` |
| `http_server.allowed_origins` | CORS allowed origins | None |
| `tcp_server.bind_address` | TCP protocol bind address | `0.0.0.0:5333` |
| `tcp_server.advertise` | Network advertisement settings | None |
| `static_device.url` | Fixed device URL | None |

## Starting the Daemon

### Method 1: Command Line

```bash
# Basic usage with default config
./target/release/minidspd

# With custom configuration file
./target/release/minidspd --config config.toml

# With verbosity
./target/release/minidspd -vv --config config.toml

# Advertise on network (requires IP and device name)
./target/release/minidspd --advertise "Living Room" --ip 192.168.1.100
```

### Method 2: Windows Batch File

```batch
@echo off
set RUST_LOG=info
set RUST_BACKTRACE=1
target\release\minidspd.exe --config config.toml
pause
```

### Method 3: System Service (Linux)

```bash
# Install as systemd service
sudo cp debian/minidsp.service /etc/systemd/system/
sudo systemctl enable minidsp
sudo systemctl start minidsp
```

## REST API Usage

### Base URL
```
http://your-server:5380
```

### API Documentation
- **Interactive Docs**: `http://your-server:5380/api`
- **OpenAPI Schema**: `http://your-server:5380/openapi.json`

### Core Endpoints

#### 1. Discover Devices
```bash
curl http://localhost:5380/devices
```

**Response:**
```json
[
  {
    "url": "usb:%5C%5C%3F%5CHID%23VID_2752%26PID_004B%26MI_03%23...",
    "version": {
      "hw_id": 31,
      "fw_major": 1,
      "fw_minor": 85,
      "dsp_version": 115,
      "serial": 901130
    },
    "product_name": "Generic"
  }
]
```

#### 2. Get Device Status
```bash
curl http://localhost:5380/devices/0
```

**Response:**
```json
{
  "master": {
    "preset": 0,
    "source": "NotInstalled",
    "volume": -39.0,
    "mute": false
  }
}
```

#### 3. Update Device Settings
```bash
curl -X POST -H "Content-Type: application/json" \
     -d '{"master":{"volume":-20, "mute":false}}' \
     http://localhost:5380/devices/0
```

#### 4. Change Preset
```bash
curl -X POST -H "Content-Type: application/json" \
     -d '{"preset":2}' \
     http://localhost:5380/devices/0/preset
```

#### 5. Update Configuration
```bash
curl -X POST -H "Content-Type: application/json" \
     -d '{"master":{"source":"Toslink"}}' \
     http://localhost:5380/devices/0/config
```

### WebSocket Endpoint
```javascript
// WebSocket connection for real-time updates
const ws = new WebSocket('ws://your-server:5380/ws');
```

## TCP Protocol Usage

The TCP server on port 5333 is compatible with official MiniDSP applications.

### Connection
```bash
# Test TCP connectivity
telnet your-server 5333
# Or with PowerShell
Test-NetConnection -ComputerName your-server -Port 5333
```

### Protocol
The TCP server uses the same protocol as the official MiniDSP applications, enabling compatibility with:
- Official MiniDSP mobile apps
- Official MiniSP desktop software
- Third-party applications

## Examples

### Python Example

```python
import requests

# Base URL
BASE_URL = "http://localhost:5380"

def get_devices():
    """List all connected MiniDSP devices"""
    response = requests.get(f"{BASE_URL}/devices")
    return response.json()

def get_device_status(device_id=0):
    """Get device status"""
    response = requests.get(f"{BASE_URL}/devices/{device_id}")
    return response.json()

def set_volume(device_id=0, volume_db=-20):
    """Set master volume"""
    data = {"master": {"volume": volume_db}}
    response = requests.post(f"{BASE_URL}/devices/{device_id}", json=data)
    return response.json()

# Usage
devices = get_devices()
if devices:
    status = get_device_status()
    print(f"Current volume: {status['master']['volume']}dB")
    
    # Set volume to -20dB
    set_volume(volume=-20)
    print("Volume set to -20dB")
```

### JavaScript Example

```javascript
const BASE_URL = 'http://localhost:5380';

// Get devices
async function getDevices() {
    const response = await fetch(`${BASE_URL}/devices`);
    return await response.json();
}

// Get device status
async function getDeviceStatus(deviceId = 0) {
    const response = await fetch(`${BASE_URL}/devices/${deviceId}`);
    return await response.json();
}

// Set volume
async function setVolume(deviceId = 0, volumeDb = -20) {
    const response = await fetch(`${BASE_URL}/devices/${deviceId}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            master: { volume: volumeDb }
        })
    });
    return await response.json();
}

// Usage
getDevices().then(devices => {
    if (devices.length > 0) {
        return getDeviceStatus();
    }
}).then(status => {
    console.log('Current volume:', status.master.volume);
    return setVolume(0, -20);
}).then(() => {
    console.log('Volume set to -20dB');
});
```

### Command Line Examples

```bash
#!/bin/bash

API_BASE="http://localhost:5380"

# List devices
echo "=== Devices ==="
curl -s $API_BASE/devices | jq -r '.[].product_name'

# Get current status
echo -e "\n=== Current Status ==="
curl -s $API_BASE/devices/0 | jq

# Mute/unmute
echo -e "\n=== Toggle Mute ==="
curl -s -X POST -H "Content-Type: application/json" \
     -d '{"master":{"mute":true}}' \
     $API_BASE/devices/0

sleep 2

curl -s -X POST -H "Content-Type: application/json" \
     -d '{"master":{"mute":false}}' \
     $API_BASE/devices/0

# Change volume gradually
echo -e "\n=== Volume Sweep ==="
for vol in -40 -30 -20 -10 0 -10 -20 -30 -40; do
    echo "Setting volume to ${vol}dB"
    curl -s -X POST -H "Content-Type: application/json" \
         -d "{\"master\":{\"volume\":${vol}}}" \
         $API_BASE/devices/0 > /dev/null
    sleep 1
done
```

## Troubleshooting

### Common Issues

#### 1. "No devices found"
```bash
# Check USB permissions (Linux)
sudo chmod 666 /dev/hidraw*
# Or add user to appropriate group
sudo usermod -a -G plugdev $USER

# Check device discovery
./target/release/minidspd -vv
```

#### 2. "Permission denied" on ports
```bash
# Use ports > 1024 or run as administrator
# Or check firewall settings
sudo ufw allow 5380
sudo ufw allow 5333
```

#### 3. CORS errors in web apps
```toml
# In config.toml
[http_server]
allowed_origins = "http://your-frontend-domain.com"
# Or allow all (not recommended for production)
allowed_origins = "*"
```

#### 4. Device not responding
```bash
# Increase verbosity for debugging
./target/release/minidspd -vvv

# Check USB connection
lsusb | grep MiniDSP

# Test device directly
./target/release/minidsp probe
```

### Debug Commands

```bash
# Verbose logging
./target/release/minidspd -vv --config config.toml

# Log to file
./target/release/minidspd --log debug.log

# Check configuration
./target/release/minidspd --help
```

### Network Testing

```bash
# Test HTTP endpoints
curl -v http://localhost:5380/devices
curl -v http://localhost:5380/devices/0

# Test TCP connectivity
telnet localhost 5333
# Or PowerShell:
Test-NetConnection -ComputerName localhost -Port 5333

# Check firewall
netstat -an | findstr :5380
netstat -an | findstr :5333
```

## Advanced Configuration

### Multiple TCP Servers
```toml
[[tcp_server]]
bind_address = "0.0.0.0:5333"
device_serial = 901130

[[tcp_server]]
bind_address = "127.0.0.1:5334"
device_index = 1
```

### Static Remote Devices
```toml
[[static_device]]
url = "tcp://192.168.1.100:5333"

[[static_device]]
url = "usb://vid_2752_pid_004b"
```

### Environment Variables
```bash
export RUST_LOG=debug          # Logging level
export RUST_BACKTRACE=1       # Error traces
export MINIDSP_LOG=/path/to/log.txt  # Log file
```

---

For more detailed information, see:
- [GitHub Repository](https://github.com/mrene/minidsp-rs)
- [OpenAPI Documentation](http://your-server:5380/api)
- [MiniDSP Official Documentation](https://www.minidsp.com/support)