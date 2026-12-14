#!/usr/bin/env bash
# Generate Lean theorems from an independent execution of the Rust encoder.
set -euo pipefail
d=$(cd "$(dirname "$0")" && pwd)
nv=$(realpath "${1:?nvdriver checkout}")
test "$(git -C "$nv" rev-parse HEAD)" = c1121e078279c175d18726fef2dbaa60e727ce1a
git -C "$nv" diff --quiet HEAD -- src
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
cp "$nv/src/nvidia/src/channels.rs" "$d/cases.rs" "$w"
RUSTUP_TOOLCHAIN=nightly-2026-05-31 rustc --edition 2024 -Cpanic=abort \
  -Coverflow-checks=yes "$w/cases.rs" -o "$w/cases"
sed '/^-- Generated cases/,$d' "$d/ChannelChecks.lean"
echo '-- Generated cases from cases.rs'
"$w/cases"
echo
echo 'end Nvdriver.Channel'
