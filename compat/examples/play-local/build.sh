#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SBT_LAUNCH="${SBT_LAUNCH:-$DIR/../../tools/sbt-launch.jar}"
unset JDK_JAVA_OPTIONS

if command -v sbt >/dev/null 2>&1; then
  SBT=(sbt)
elif [ -f "$SBT_LAUNCH" ]; then
  SBT=(java -jar "$SBT_LAUNCH")
else
  echo "missing sbt or SBT_LAUNCH=$SBT_LAUNCH" >&2
  exit 2
fi

cd "$DIR"
"${SBT[@]}" stage
