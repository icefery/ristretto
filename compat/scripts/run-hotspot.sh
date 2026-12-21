#!/usr/bin/env bash
set -euo pipefail

if [ -n "${JDK_HOME:-}" ] && [ -x "$JDK_HOME/bin/java" ]; then
  JAVA="$JDK_HOME/bin/java"
elif [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/java" ]; then
  JAVA="$JAVA_HOME/bin/java"
else
  JAVA="java"
fi

unset JDK_JAVA_OPTIONS
exec "$JAVA" "$@"
