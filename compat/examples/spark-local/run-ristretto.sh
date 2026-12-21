#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
if [ ! -f "$DIR/target/classpath.txt" ]; then
  echo "missing $DIR/target/classpath.txt; run build.sh" >&2
  exit 2
fi
CP="$DIR/target/classes:$(<"$DIR/target/classpath.txt")"
OPENS=(
  --add-opens java.base/java.lang=ALL-UNNAMED
  --add-opens java.base/java.lang.invoke=ALL-UNNAMED
  --add-opens java.base/java.lang.reflect=ALL-UNNAMED
  --add-opens java.base/java.io=ALL-UNNAMED
  --add-opens java.base/java.net=ALL-UNNAMED
  --add-opens java.base/java.nio=ALL-UNNAMED
  --add-opens java.base/java.util=ALL-UNNAMED
  --add-opens java.base/java.util.concurrent=ALL-UNNAMED
  --add-opens java.base/java.util.concurrent.atomic=ALL-UNNAMED
  --add-opens java.base/sun.nio.ch=ALL-UNNAMED
  --add-opens java.base/sun.nio.cs=ALL-UNNAMED
  --add-opens java.base/sun.security.action=ALL-UNNAMED
  --add-opens java.base/sun.util.calendar=ALL-UNNAMED
  --add-exports java.base/sun.nio.ch=ALL-UNNAMED
  --add-exports java.base/sun.nio.cs=ALL-UNNAMED
  --add-exports java.base/sun.security.action=ALL-UNNAMED
  --add-exports java.base/sun.util.calendar=ALL-UNNAMED
)
exec "$DIR/../../scripts/run-ristretto.sh" "${OPENS[@]}" --classpath "$CP" org.example.SparkProbe
