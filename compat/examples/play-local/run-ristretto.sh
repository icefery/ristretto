#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
STAGE="$DIR/target/universal/stage"
if [ ! -d "$STAGE/lib" ]; then
  echo "missing $STAGE/lib; run sbt stage" >&2
  exit 2
fi
CP="$STAGE/conf"
for jar in "$STAGE"/lib/*.jar; do
  CP="$CP:$jar"
done
rm -f /tmp/play-local.pid
exec "$DIR/../../scripts/run-ristretto.sh" \
  -Dpidfile.path=/tmp/play-local.pid \
  -Dplay.server.http.port=18086 \
  -Dhttp.port=18086 \
  --classpath "$CP" play.core.server.ProdServerStart
