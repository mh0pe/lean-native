#!/usr/bin/env bash
# Run on x86-64 with Lean 4.36.0.
set -euo pipefail
d=$(cd "$(dirname "$0")" && pwd)
nv=$(realpath "${1:?nvdriver checkout}")
test "$(git -C "$nv" rev-parse HEAD)" = c1121e078279c175d18726fef2dbaa60e727ce1a
git -C "$nv" diff --quiet HEAD -- src
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
python3 "$d/check.py"
cp "$nv/src/nvidia/src/le.rs" "$d/native.rs" "$w/"
RUSTUP_TOOLCHAIN=nightly-2026-05-31 rustc --edition 2024 -Coverflow-checks=yes \
    -Cpanic=abort "$w/native.rs" -o "$w/cases"
cp "$d/GetChecked.lean" "$w/Native.lean"
echo 'namespace nv_rs_core' >>"$w/Native.lean"
"$w/cases" >>"$w/Native.lean"
echo 'end nv_rs_core' >>"$w/Native.lean"
test "$(grep -c '^example ' "$w/Native.lean")" = 198
lean -j1 "$w/Native.lean"
echo '198 Rust reader results matched.'
