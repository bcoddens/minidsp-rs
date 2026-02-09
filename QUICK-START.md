# Quick Start Guide

## 1. Build and Start

```bash
# Build
cargo build --release -p minidsp-daemon

# Start with network config
./target/release/minidspd --config flox-config.toml
```

## 2. Verify Running

- HTTP Server: `http://localhost:5380` ✓
- TCP Server: `localhost:5333` ✓

## 3. Test API

```bash
# List devices
curl http://localhost:5380/devices

# Get status
curl http://localhost:5380/devices/0

# Interactive docs
# Open: http://localhost:5380/api
```

## 4. Control Device

```bash
# Set volume
curl -X POST -H "Content-Type: application/json" \
     -d '{"master":{"volume":-20}}' \
     http://localhost:5380/devices/0

# Mute/unmute
curl -X POST -H "Content-Type: application/json" \
     -d '{"master":{"mute":true}}' \
     http://localhost:5380/devices/0
```

## 5. Network Access

Access from other devices using your IP:
- API: `http://YOUR_IP:5380`
- Docs: `http://YOUR_IP:5380/api`

Find your IP: `ipconfig` (Windows) or `ip addr` (Linux)

**That's it! Your MiniDSP is now network-controlled!** 🎵