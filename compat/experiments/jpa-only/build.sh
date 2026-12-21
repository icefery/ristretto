#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
MVN="${MVN:-mvn}"
unset JDK_JAVA_OPTIONS
if [ -n "${JDK_HOME:-}" ]; then
  export JAVA_HOME="$JDK_HOME"
fi

"$MVN" -q -f "$DIR/pom.xml" -Dmaven.test.skip=true package
"$MVN" -q -f "$DIR/pom.xml" dependency:build-classpath \
  -Dmdep.outputFile="$DIR/target/classpath.txt" \
  -Dmdep.includeScope=runtime
