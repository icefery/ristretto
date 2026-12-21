#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
JAR="$DIR/target/sandbox-spring-jpa-0.1.0.jar"
if [ ! -f "$JAR" ]; then
  echo "missing $JAR; run build.sh" >&2
  exit 2
fi
export DB_URL="${DB_URL:-jdbc:postgresql://127.0.0.1:5432/postgres}"
export DB_USER="${DB_USER:-postgres}"
export DB_PASSWORD="${DB_PASSWORD:-postgres}"
ARGS=()
if [ -n "${RISTRETTO_EXTRA_ARGS:-}" ]; then
  read -r -a ARGS <<< "$RISTRETTO_EXTRA_ARGS"
fi
exec "$DIR/../../scripts/run-ristretto.sh" ${ARGS[@]+"${ARGS[@]}"} --jar "$JAR" \
  --server.port=18088 --server.address=127.0.0.1 \
  --logging.level.root=info
