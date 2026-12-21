#!/usr/bin/env bash
set -euo pipefail

LAB="$(cd "$(dirname "$0")/.." && pwd)"
BIN="${RISTRETTO_JAVA:-$LAB/bin/java}"
JDK="${RISTRETTO_JDK_HOME:-${JDK_HOME:-${JAVA_HOME:-}}}"

if [ ! -x "$BIN" ]; then
  echo "missing $BIN; run scripts/build-cli.sh" >&2
  exit 2
fi
if [ -z "$JDK" ] || [ ! -d "$JDK" ]; then
  echo "missing JDK home; set JDK_HOME or RISTRETTO_JDK_HOME" >&2
  exit 2
fi

export RISTRETTO_JDK_HOME="$JDK"
exec "$BIN" "$@"
