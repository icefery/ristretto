#!/usr/bin/env bash
set -euo pipefail

COMPAT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib.sh
source "$COMPAT_ROOT/ci/lib.sh"

cd "$COMPAT_ROOT/.."

run_expect java-hello HELLO 180 \
  bash "$COMPAT_ROOT/examples/java-hello/run.sh"

run_ok scala212-build 300 \
  bash "$COMPAT_ROOT/examples/scala212-hello/build.sh"
run_expect scala212 SCALA212_OK 120 \
  bash "$COMPAT_ROOT/examples/scala212-hello/run-ristretto.sh"

run_ok spring-web-build 300 \
  bash "$COMPAT_ROOT/examples/spring-boot-web/build.sh"
run_ok quarkus-build 300 \
  bash "$COMPAT_ROOT/examples/quarkus-local/build.sh"
run_ok ktor-build 300 \
  bash "$COMPAT_ROOT/examples/ktor-local/build.sh"
run_ok play-build 900 \
  bash "$COMPAT_ROOT/examples/play-local/build.sh"
run_ok flink-build 300 \
  bash "$COMPAT_ROOT/examples/flink-local/build.sh"
run_ok spark-build 600 \
  bash "$COMPAT_ROOT/examples/spark-local/build.sh"

run_expect flink FLINK_DONE 240 \
  bash "$COMPAT_ROOT/examples/flink-local/run-ristretto.sh"
run_expect spark SPARK_COUNT=3 240 \
  bash "$COMPAT_ROOT/examples/spark-local/run-ristretto.sh"

start_service spring-web-classpath 18081 240 \
  bash "$COMPAT_ROOT/examples/spring-boot-web/run-ristretto.sh"
start_service spring-web-fat 18087 240 \
  bash "$COMPAT_ROOT/examples/spring-boot-web/run-fatjar-ristretto.sh"
start_service quarkus 18085 240 \
  bash "$COMPAT_ROOT/examples/quarkus-local/run-ristretto.sh"
start_service ktor 18084 240 \
  bash "$COMPAT_ROOT/examples/ktor-local/run-ristretto.sh"
start_service play 18086 240 \
  bash "$COMPAT_ROOT/examples/play-local/run-ristretto.sh"
