#!/usr/bin/env bash
# Run only LLBC preprocessing on the full default nv-rs-core library.
# Requires the same Charon binary (including the raised recursion limit)
# as the full JSON extraction in ../core.sh.
set -euo pipefail
nv=$(realpath "${1:?nvdriver checkout}")
out=$(realpath -m "${2:?output directory}")
tool=$(realpath "${3:?patched Aeneas binary}")
test -x "$tool"
test "$(git -C "$nv" rev-parse HEAD)" = c1121e078279c175d18726fef2dbaa60e727ce1a
git -C "$nv" diff --quiet HEAD -- src
mkdir -p "$out"
export CARGO_TARGET_DIR="$out/target" RUSTUP_TOOLCHAIN=nightly-2026-11-25
ulimit -s 65536
cd "$nv/src/nvidia"
input="$out/NvCore.llbc.postcard"
MALLOC_ARENA_MAX=2 RAYON_NUM_THREADS=1 charon cargo --preset=aeneas --sysroot default --error-on-warnings \
  --no-code-duplication --format postcard --dest-file="$input" -- --lib
sha256sum "$input"
OCAMLRUNPARAM=o=34 "$tool" -no-progress-bar -backend lean -prepasses-only "$input" | tee "$out/prepasses.log"
grep -Fxq 'LLBC preprocessing only: structured=27913->27913 errors=0->0 other=893->893' "$out/prepasses.log"
