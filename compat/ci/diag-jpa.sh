#!/usr/bin/env bash
set -uo pipefail

ROOT="${GITHUB_WORKSPACE:?}"
JAR="${JPA_JAR:?}"
TARGET_DIR="${CARGO_TARGET_DIR:-$HOME/.cache/ristretto-bisect-target}"
LOG_DIR="${DIAG_LOG_DIR:-$GITHUB_WORKSPACE/diag-logs}"
NAME="${DIAG_NAME:-run}"
RISTRETTO_ARGS="${RISTRETTO_ARGS:-}"
WAIT_SECS="${WAIT_SECS:-420}"
DIAG_AT="${DIAG_AT:-150 330}"
mkdir -p "$LOG_DIR"
cd "$ROOT"

sha=$(git rev-parse --short HEAD)
echo "=== diag $NAME: sha=$sha ristretto_args='$RISTRETTO_ARGS' wait=$WAIT_SECS diag_at='$DIAG_AT'"
build_log="$LOG_DIR/$NAME.build.log"
run_log="$LOG_DIR/$NAME.run.log"

if ! CARGO_PROFILE_RELEASE_LTO=off CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 \
  cargo build --locked -p ristretto_java --release \
    --no-default-features --features tls-rustls-aws-lc-rs >"$build_log" 2>&1; then
  echo "BUILD_FAILED $NAME $sha"
  tail -n 120 "$build_log" || true
  exit 125
fi

BIN="$TARGET_DIR/release/java"
if [ ! -x "$BIN" ]; then
  echo "MISSING_BINARY $NAME $sha $BIN"
  exit 125
fi

collect_diag() {
  local tag="$1"
  local out="$LOG_DIR/$NAME.diag.$tag"
  local t st _ ut stt
  echo "--- collect $NAME diag $tag at $(date -u +%FT%TZ)"
  {
    date -u +%FT%TZ
    ps -o pid,etime,time,pcpu,pmem,rss,nlwp,stat -p "$pid"
    grep -E '^(State|Threads|voluntary_ctxt_switches|nonvoluntary_ctxt_switches)' "/proc/$pid/status"
  } >"$out.process.txt" 2>&1 || true
  top -b -n 2 -d 2 -H -p "$pid" 2>&1 | awk '/^top -/{n++} n==2' | sed -n '1,60p' >"$out.top.txt" || true
  : >"$out.threads.txt"
  for t in "/proc/$pid/task"/*; do
    [ -r "$t/comm" ] || continue
    read -r st _ _ _ _ _ _ _ _ _ _ ut stt _ < <(sed 's/.*) //' "$t/stat" 2>/dev/null)
    printf '%s | %s | wchan=%s | state=%s | utime=%s | stime=%s\n' \
      "$(basename "$t")" "$(cat "$t/comm")" "$(cat "$t/wchan" 2>/dev/null)" "$st" "$ut" "$stt" \
      >>"$out.threads.txt" || true
  done
  timeout 45 "$JAVA_HOME/bin/jstack" "$pid" >"$out.jstack.txt" 2>&1 || echo "jstack exit=$?" >>"$out.jstack.txt"
  timeout 45 "$JAVA_HOME/bin/jcmd" "$pid" Thread.print -l >"$out.jcmd.txt" 2>&1 || echo "jcmd exit=$?" >>"$out.jcmd.txt"
  sudo timeout 120 gdb -p "$pid" -batch -ex 'set pagination off' -ex 'thread apply all bt 60' \
    >"$out.gdb.txt" 2>&1 || echo "gdb exit=$?" >>"$out.gdb.txt"
}

export DB_URL="${DB_URL:-jdbc:postgresql://127.0.0.1:5432/postgres}"
export DB_USER="${DB_USER:-postgres}"
export DB_PASSWORD="${DB_PASSWORD:-postgres}"

extra_args=()
if [ -n "$RISTRETTO_ARGS" ]; then
  read -r -a extra_args <<<"$RISTRETTO_ARGS"
fi
RISTRETTO_JDK_HOME="$JAVA_HOME" "$BIN" "${extra_args[@]}" --jar "$JAR" \
  --server.port=18088 --server.address=127.0.0.1 \
  --logging.level.root=info >"$run_log" 2>&1 &
pid=$!
started=$(date +%s)
echo "--- launched pid=$pid at $(date -u +%FT%TZ)"

ready=0
body=""
next_diag=0
read -r -a diag_points <<<"$DIAG_AT"
for ((i = 0; i < WAIT_SECS; i++)); do
  if body=$(curl -fsS --max-time 2 http://127.0.0.1:18088/ping 2>/dev/null) && [ "$body" = "pong" ]; then
    ready=1
    break
  fi
  if ! kill -0 "$pid" 2>/dev/null; then
    break
  fi
  if ((next_diag < ${#diag_points[@]})) && ((i + 1 >= diag_points[next_diag])); then
    collect_diag "T${diag_points[next_diag]}"
    next_diag=$((next_diag + 1))
  fi
  sleep 1
done
elapsed=$(( $(date +%s) - started ))
echo "--- loop ended ready=$ready elapsed=${elapsed}s at $(date -u +%FT%TZ)"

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
  echo "PASS $NAME $sha elapsed=${elapsed}s"
  exit 0
fi

echo "FAIL $NAME $sha elapsed=${elapsed}s"
tail -n 120 "$run_log" || true
exit 1
