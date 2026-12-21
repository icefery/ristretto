#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
CP_FILE="${FLINK_CLASSPATH_FILE:-$DIR/target/classpath-nohadoopfs.txt}"
if [ ! -f "$CP_FILE" ]; then
  echo "missing $CP_FILE; run build.sh" >&2
  exit 2
fi
CP="$DIR/target/classes:$(<"$CP_FILE")"
exec "$DIR/../../scripts/run-ristretto.sh" "$@" --classpath "$CP" org.example.FlinkProbe
