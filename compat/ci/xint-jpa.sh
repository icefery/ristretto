#!/usr/bin/env bash
set -uo pipefail

ROOT="${GITHUB_WORKSPACE:?}"
JAR="${JPA_JAR:?}"
TARGET_DIR="${CARGO_TARGET_DIR:-$HOME/.cache/ristretto-bisect-target}"
LOG_DIR="${BISECT_LOG_DIR:-$RUNNER_TEMP/bisect-logs}"
mkdir -p "$LOG_DIR"
cd "$ROOT"

sha=$(git rev-parse HEAD)
subject=$(git log -1 --format=%s)
echo "=== xint testing $sha $subject"
build_log="$LOG_DIR/$sha.build.log"
run_log="$LOG_DIR/$sha.run.log"

if ! CARGO_PROFILE_RELEASE_LTO=off CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 \
  cargo build --locked -p ristretto_java --release \
    --no-default-features --features tls-rustls-aws-lc-rs >"$build_log" 2>&1; then
  echo "BUILD_FAILED $sha"
  tail -n 120 "$build_log" || true
  exit 125
fi

BIN="$TARGET_DIR/release/java"
if [ ! -x "$BIN" ]; then
  echo "MISSING_BINARY $sha $BIN"
  exit 125
fi

export DB_URL="${DB_URL:-jdbc:postgresql://127.0.0.1:5432/postgres}"
export DB_USER="${DB_USER:-postgres}"
export DB_PASSWORD="${DB_PASSWORD:-postgres}"

RISTRETTO_JDK_HOME="$JAVA_HOME" "$BIN" -Xint --jar "$JAR" \
  --server.port=18088 --server.address=127.0.0.1 \
  --logging.level.root=info >"$run_log" 2>&1 &
pid=$!

ready=0
body=""
for ((i = 0; i < 1800; i++)); do
  if body=$(curl -fsS --max-time 2 http://127.0.0.1:18088/ping 2>/dev/null) && [ "$body" = "pong" ]; then
    ready=1
    break
  fi
  if ! kill -0 "$pid" 2>/dev/null; then
    break
  fi
  sleep 1
done

if kill -0 "$pid" 2>/dev/null; then
  kill -TERM "$pid" 2>/dev/null || true
  for ((i = 0; i < 20; i++)); do
    if ! kill -0 "$pid" 2>/dev/null; then
      break
    fi
    sleep 0.2
  done
  kill -KILL "$pid" 2>/dev/null || true
fi
wait "$pid" 2>/dev/null || true

if [ "$ready" -eq 1 ]; then
  echo "PASS $sha"
  exit 0
fi

echo "FAIL $sha"
tail -n 120 "$run_log" || true
exit 1
