#!/usr/bin/env bash
set -euo pipefail

LAB="$(cd "$(dirname "$0")/.." && pwd)"
SRC="${RISTRETTO_SRC:-$(cd "$LAB/.." && pwd)}"

if [ ! -f "$SRC/Cargo.toml" ]; then
  echo "missing Ristretto source at $SRC" >&2
  echo "set RISTRETTO_SRC to a Ristretto checkout" >&2
  exit 2
fi

cargo build -p ristretto_java --release --manifest-path "$SRC/Cargo.toml" \
  --no-default-features --features tls-rustls-aws-lc-rs
mkdir -p "$LAB/bin"
cp "$SRC/target/release/java" "$LAB/bin/java"
echo "built $LAB/bin/java"
