#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
JAR="$DIR/target/quarkus-local-probe-0.1.0-runner.jar"
if [ ! -f "$JAR" ]; then
  echo "missing $JAR; run build.sh" >&2
  exit 2
fi
exec "$DIR/../../scripts/run-ristretto.sh" --jar "$JAR"
