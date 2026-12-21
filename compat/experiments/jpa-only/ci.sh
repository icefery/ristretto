#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
COMPAT_ROOT="$(cd "$DIR/../.." && pwd)"
# shellcheck source=../ci/lib.sh
source "$COMPAT_ROOT/ci/lib.sh"

run_ok jpa-only-build 300 bash "$DIR/build.sh"
run_expect jpa-only JPA_ONLY_DONE 300 bash "$DIR/run-ristretto.sh"
