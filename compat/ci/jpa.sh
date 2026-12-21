#!/usr/bin/env bash
set -euo pipefail

COMPAT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib.sh
source "$COMPAT_ROOT/ci/lib.sh"

cd "$COMPAT_ROOT/.."

run_ok spring-jpa-build 300 \
  bash "$COMPAT_ROOT/examples/spring-boot-jpa/build.sh"
start_service spring-jpa 18088 300 \
  bash "$COMPAT_ROOT/examples/spring-boot-jpa/run-fatjar-ristretto.sh"
