# MiniDSP Daemon Flox Environment

This directory contains a flox environment configuration for running the MiniDSP daemon with REST API access.

## Setup

1. Install flox: https://flox.dev/docs/getting-started/install

2. Initialize the environment:
```bash
flox init
```

3. Activate the environment:
```bash
flox activate
```

## Building and Running

In the flox environment:

```bash
# Build the daemon
cargo build --release -p minidsp-daemon

# Run with network configuration
cargo run -p minidsp-daemon -- --config flox-config.toml

# Or run directly the built binary
./target/release/minidspd --config flox-config.toml
```

## Network Access

The daemon will be available on:
- HTTP REST API: `http://localhost:5380`
- TCP Protocol: `0.0.0.0:5333` (for official apps)

## Configuration

Edit `flox-config.toml` to customize:
- Bind addresses
- CORS settings
- Static device configurations
- TCP server settings

## API Documentation

Once running, access the OpenAPI documentation:
- Swagger UI: `http://localhost:5380/api`
- OpenAPI JSON: `http://localhost:5380/openapi.json`

## Environment Details

The flox environment includes:
- Rust toolchain (from rust-toolchain.toml)
- System dependencies (libusb, pkg-config, etc.)
- Cross-platform support for Windows/Linux/macOS
- Network-accessible daemon configuration