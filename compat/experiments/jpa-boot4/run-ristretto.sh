#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
if [ ! -f "$DIR/target/classpath.txt" ]; then
  echo "missing $DIR/target/classpath.txt; run build.sh" >&2
  exit 2
fi
CP="$DIR/target/classes:$(<"$DIR/target/classpath.txt")"
exec "$DIR/../../scripts/run-ristretto.sh" --classpath "$CP" org.example.boot4.JpaBoot4Application
