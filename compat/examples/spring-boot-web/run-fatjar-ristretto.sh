#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
JAR="$DIR/target/sandbox-spring-0.1.0.jar"
if [ ! -f "$JAR" ]; then
  echo "missing $JAR; run build.sh" >&2
  exit 2
fi
exec "$DIR/../../scripts/run-ristretto.sh" --jar "$JAR" \
  --server.port=18087 --server.address=127.0.0.1
