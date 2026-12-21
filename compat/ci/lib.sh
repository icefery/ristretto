#!/usr/bin/env bash
set -euo pipefail

COMPAT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="${COMPAT_LOG_DIR:-$COMPAT_ROOT/logs}"
mkdir -p "$LOG_DIR"

ACTIVE_PIDS=()

stop_pid() {
  local pid="$1"
  local attempt
  if kill -0 "$pid" 2>/dev/null; then
    kill -TERM "$pid" 2>/dev/null || true
    for attempt in $(seq 1 10); do
      if ! kill -0 "$pid" 2>/dev/null; then
        break
      fi
      sleep 0.2
    done
    if kill -0 "$pid" 2>/dev/null; then
      kill -KILL "$pid" 2>/dev/null || true
    fi
  fi
  wait "$pid" 2>/dev/null || true
}

cleanup_services() {
  local pid
  for pid in "${ACTIVE_PIDS[@]:-}"; do
    if [ -n "$pid" ]; then
      stop_pid "$pid"
    fi
  done
}

trap cleanup_services EXIT

run_ok() {
  local name="$1"
  local timeout_s="$2"
  shift 2
  local log="$LOG_DIR/$name.log"
  echo "=== $name"
  if ! timeout "${timeout_s}s" "$@" >"$log" 2>&1; then
    echo "FAIL $name: command failed or timed out"
    tail -n 120 "$log" || true
    return 1
  fi
  echo "PASS $name"
}

run_expect() {
  local name="$1"
  local expected="$2"
  local timeout_s="$3"
  shift 3
  local log="$LOG_DIR/$name.log"
  echo "=== $name"
  if ! timeout "${timeout_s}s" "$@" >"$log" 2>&1; then
    echo "FAIL $name: command failed or timed out"
    tail -n 120 "$log" || true
    return 1
  fi
  if ! grep -Fq -- "$expected" "$log"; then
    echo "FAIL $name: missing expected output '$expected'"
    tail -n 120 "$log" || true
    return 1
  fi
  echo "PASS $name"
}

start_service() {
  local name="$1"
  local port="$2"
  local timeout_s="$3"
  shift 3
  local log="$LOG_DIR/$name.log"
  echo "=== $name"
  "$@" >"$log" 2>&1 &
  local pid=$!
  ACTIVE_PIDS+=("$pid")
  local start=$SECONDS
  local ready=0
  local body
  while [ $((SECONDS - start)) -lt "$timeout_s" ]; do
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "FAIL $name: process exited before /ping"
      tail -n 120 "$log" || true
      return 1
    fi
    if body=$(curl -fsS --max-time 2 "http://127.0.0.1:$port/ping" 2>/dev/null) && [ "$body" = "pong" ]; then
      ready=1
      break
    fi
    sleep 1
  done
  if [ "$ready" -ne 1 ]; then
    echo "FAIL $name: no /ping within ${timeout_s}s"
    tail -n 120 "$log" || true
    stop_pid "$pid"
    return 1
  fi
  echo "PASS $name $((SECONDS - start))s"
  stop_pid "$pid"
}
