#!/usr/bin/env bash
# Work in fresh directories. Use unmodified source in the given checkout.
set -euo pipefail
nv=$(realpath "${1:?nvdriver checkout}")
out=$(realpath -m "${2:?empty output path}")
here=$(cd "$(dirname "$0")" && pwd)
test "$(git -C "$nv" rev-parse HEAD)" = c1121e078279c175d18726fef2dbaa60e727ce1a
git -C "$nv" diff --quiet HEAD -- src
mkdir "$out"
mkdir -p "$out"/{expected_output,bindings,NvAbi,scalar,subset/compute}
export CARGO_TARGET_DIR="$out/target"
export RUSTUP_TOOLCHAIN=nightly-2026-11-25
cd "$nv/src/nvidia"
charon cargo --sysroot default --preset=aeneas --start-from crate::compute::gv100::expected_output --dest-file="$out/expected_output.llbc" -- --lib
charon cargo --sysroot default --preset=aeneas --start-from crate::compute::gv100 --dest-file="$out/bindings.llbc" -- --lib
cd "$nv/src/common/abi"
charon cargo --preset=aeneas --dest-file="$out/NvAbi.llbc" -- --lib
cd "$out"
for n in expected_output bindings NvAbi; do
  aeneas -no-progress-bar -backend lean -dest "$n" "$n.llbc"
done
cp expected_output/ExpectedOutput.lean .
python3 "$here/model_gv100.py" bindings/Bindings.lean Bindings.lean
python3 "$here/model_abi.py" NvAbi/NvAbi.lean NvAbi.lean
for n in ExpectedOutput Bindings NvAbi; do cmp "$n.lean" "$here/aeneas/$n.lean"; done
sed -n '/^pub const fn expected_output/,/^}/p' "$nv/src/nvidia/src/compute/gv100.rs" >scalar/lib.rs
cmp scalar/lib.rs "$here/anneal/lib.rs"
export RUSTUP_TOOLCHAIN=nightly-2026-05-31
sysroot=$(rustc --print sysroot)
export LD_LIBRARY_PATH="$sysroot/lib:${LD_LIBRARY_PATH:-}"
# Compile the original driver modules together, preserving their module paths.
cp "$nv/src/nvidia/src"/{compute,channels}.rs subset/
cp "$nv/src/nvidia/src/compute"/{gv100.rs,native_hello_sm70.bin} subset/compute/
printf '#![no_std]\n#![forbid(unsafe_code)]\npub mod channels;\npub mod compute;\n' >subset/lib.rs
capture() {
  local src=$1 selection=$2 dest=$3
  local -a files=()
  while IFS= read -r -d '' f; do files+=(--source-file "$f"); done \
    < <(find "$src" -type f \( -name '*.rs' -o -name '*.bin' \) -print0 | sort -z)
  anneal-rustc-capture capture --sysroot "$sysroot" --target x86_64-unknown-linux-gnu \
    --panic abort --overflow-checks --crate-name nv_capture --source-root "$src" \
    --crate-root "$src/lib.rs" "${files[@]}" --select "$selection" --out-dir "$out/$dest"
}
capture subset compute::gv100::expected_output mir
cmp mir/Captured.lean "$here/anneal/Captured.lean"
capture "$nv/src/common/abi/src" check mir-abi
cmp mir-abi/Captured.lean "$here/anneal/abi/Captured.lean"
