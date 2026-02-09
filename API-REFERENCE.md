# MiniDSP Daemon API Reference

## Base URL
```
http://your-server:5380
```

## Authentication
None (local network access only)

## Core Endpoints

### GET /devices
List all connected MiniDSP devices.

**Response:**
```json
[
  {
    "url": "usb://%5C%5C%3F%5CHID%23VID_2752%26PID_004B...",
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

### GET /devices/{deviceIndex}
Get master status for a specific device.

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

### POST /devices/{deviceIndex}
Update master status (volume, mute, source, preset).

**Request Body:**
```json
{
  "master": {
    "volume": -20.0,     // Volume in dB (-80 to 0)
    "mute": false,       // Mute status
    "source": "Toslink", // Input source
    "preset": 1          // Preset number (0-3)
  }
}
```

### POST /devices/{deviceIndex}/preset
Change active preset.

**Request Body:**
```json
{
  "preset": 2
}
```

### POST /devices/{deviceIndex}/config
Update device configuration.

**Request Body:**
```json
{
  "master": {
    "source": "Toslink"
  }
}
```

## Schema Endpoints

### GET /devices/get.schema
JSON schema for device list response.

### GET /devices/{deviceIndex}/get.schema
JSON schema for device status response.

### GET /devices/{deviceIndex}/post.schema
JSON schema for device update requests.

### GET /devices/{deviceIndex}/config/post.schema
JSON schema for configuration update requests.

## WebSocket

### WS /ws
Real-time device updates and control.

```javascript
const ws = new WebSocket('ws://your-server:5380/ws');
```

## Error Responses

All errors return JSON with error details:

```json
{
  "error": "Device not found",
  "code": 404
}
```

## HTTP Status Codes

- `200` - Success
- `400` - Bad Request
- `404` - Not Found
- `500` - Internal Server Error

## Data Types

### Master Status
- `preset`: Integer (0-3) - Active preset
- `source`: String - Input source name
- `volume`: Float (-80.0 to 0.0) - Volume in dB
- `mute`: Boolean - Mute status

### Device Version
- `hw_id`: Integer - Hardware ID
- `fw_major`: Integer - Firmware major version
- `fw_minor`: Integer - Firmware minor version
- `dsp_version`: Integer - DSP version
- `serial`: Integer - Device serial number

## Examples

### Set Volume
```bash
curl -X POST -H "Content-Type: application/json" \
     -d '{"master":{"volume":-25}}' \
     http://localhost:5380/devices/0
```

### Mute Device
```bash
curl -X POST -H "Content-Type: application/json" \
     -d '{"master":{"mute":true}}' \
     http://localhost:5380/devices/0
```

### Change Input Source
```bash
curl -X POST -H "Content-Type: application/json" \
     -d '{"master":{"source":"Toslink"}}' \
     http://localhost:5380/devices/0
```

### Switch Preset
```bash
curl -X POST -H "Content-Type: application/json" \
     -d '{"preset":2}' \
     http://localhost:5380/devices/0/preset
```