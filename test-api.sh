#!/usr/bin/env bash

set -u

BASE_URL="${BASE_URL:-http://localhost:5380}"
FAILURES=0

if command -v curl.exe >/dev/null 2>&1; then
  CURL_BIN="curl.exe"
  CURL_NULL="NUL"
elif command -v curl >/dev/null 2>&1; then
  CURL_BIN="curl"
  CURL_NULL="/dev/null"
else
  echo "[FATAL] curl is required but was not found."
  exit 2
fi

if command -v jq >/dev/null 2>&1; then
  HAS_JQ=1
else
  HAS_JQ=0
fi

print_step() {
  echo ""
  echo "$1"
}

check_status() {
  local name="$1"
  local path="$2"
  local expected="$3"

  local status
  if ! status="$("${CURL_BIN}" -s -o "${CURL_NULL}" -w "%{http_code}" "${BASE_URL}${path}" 2>/dev/null)"; then
    status="000"
  fi

  if [[ "$status" == "$expected" ]]; then
    echo "[PASS] ${name}: ${status}"
  else
    echo "[FAIL] ${name}: expected ${expected}, got ${status}"
    FAILURES=$((FAILURES + 1))
  fi
}

echo "Testing MiniDSP Daemon REST API"
echo "================================"
echo "Base URL: ${BASE_URL}"

print_step "1. API docs endpoint"
check_status "GET /api" "/api" "200"

print_step "2. OpenAPI schema"
check_status "GET /openapi.json" "/openapi.json" "200"

if (( HAS_JQ == 1 )); then
  OPENAPI_PATHS="$("${CURL_BIN}" -s "${BASE_URL}/openapi.json" 2>/dev/null | jq -r '.paths | keys[]' 2>/dev/null || true)"
else
  OPENAPI_PATHS=""
fi
if [[ -n "${OPENAPI_PATHS}" ]]; then
  echo "[INFO] OpenAPI paths:"
  echo "${OPENAPI_PATHS}" | sed 's/^/  - /'
else
  echo "[WARN] Could not parse OpenAPI paths (is jq installed?)"
fi

print_step "3. Devices list endpoint"
check_status "GET /devices" "/devices" "200"

DEVICES_JSON="$("${CURL_BIN}" -s "${BASE_URL}/devices" 2>/dev/null || echo "[]")"
if (( HAS_JQ == 1 )); then
  DEVICE_COUNT="$(printf '%s' "${DEVICES_JSON}" | jq 'length' 2>/dev/null || echo "0")"
else
  DEVICE_COUNT=0
fi
echo "[INFO] Detected devices: ${DEVICE_COUNT}"

print_step "4. Device-specific endpoint behavior"
if [[ "${DEVICE_COUNT}" =~ ^[0-9]+$ ]] && (( DEVICE_COUNT > 0 )); then
  check_status "GET /devices/0 (device present)" "/devices/0" "200"
else
  if ! status="$("${CURL_BIN}" -s -o "${CURL_NULL}" -w "%{http_code}" "${BASE_URL}/devices/0" 2>/dev/null)"; then
    status="000"
  fi
  if [[ "${status}" == "500" || "${status}" == "404" ]]; then
    echo "[PASS] GET /devices/0 without devices: got expected non-ready status ${status}"
  else
    echo "[FAIL] GET /devices/0 without devices: expected 500 or 404, got ${status}"
    FAILURES=$((FAILURES + 1))
  fi
fi

print_step "Summary"
if (( FAILURES == 0 )); then
  echo "All API checks passed."
  exit 0
else
  echo "${FAILURES} check(s) failed."
  exit 1
fi
