#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
LAB="$DIR/../.."
unset JDK_JAVA_OPTIONS
JAVAC="${JDK_HOME:+$JDK_HOME/bin/javac}"
JAVAC="${JAVAC:-javac}"
mkdir -p "$DIR/classes"
"$JAVAC" -d "$DIR/classes" "$DIR/Hello.java"

"$LAB/scripts/run-hotspot.sh" -cp "$DIR/classes" Hello
"$LAB/scripts/run-ristretto.sh" --classpath "$DIR/classes" Hello
