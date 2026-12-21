#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
MVN="${MVN:-mvn}"
PROFILE="${1:-}"
if [ -n "$PROFILE" ]; then
  CP_FILE="$DIR/target/classpath-$PROFILE.txt"
else
  CP_FILE="$DIR/target/classpath.txt"
fi
unset JDK_JAVA_OPTIONS
if [ -n "${JDK_HOME:-}" ]; then
  export JAVA_HOME="$JDK_HOME"
fi

run_mvn() {
  if [ -n "$PROFILE" ]; then
    "$MVN" -q -f "$DIR/pom.xml" "-P$PROFILE" "$@"
  else
    "$MVN" -q -f "$DIR/pom.xml" "$@"
  fi
}

run_mvn -Dmaven.test.skip=true package
run_mvn dependency:build-classpath \
  -Dmdep.outputFile="$CP_FILE" \
  -Dmdep.includeScope=runtime \
  -Dmdep.regenerateFile=true

if [ -z "$PROFILE" ]; then
  tr ':' '\n' < "$DIR/target/classpath.txt" | awk '!/flink-hadoop-fs-/' | paste -sd: - > "$DIR/target/classpath-nohadoopfs.txt"
fi
