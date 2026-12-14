#!/usr/bin/env bash
# Reproduce the entire default nv-rs-core Charon extraction or the current
# whole-crate translation attempts. Failures from either translator propagate.
set -euo pipefail
nv=$(realpath "${1:?nvdriver checkout}")
out=$(realpath -m "${2:?work directory}")
mode=${3:?charon, aeneas, anneal anneal-extended or anneal-channel}
test "$(git -C "$nv" rev-parse HEAD)" = c1121e078279c175d18726fef2dbaa60e727ce1a
git -C "$nv" diff --quiet HEAD -- src
if [[ $mode = charon ]]; then
  charon_repo=$(realpath "${4:?Charon checkout with submodules}")
fi
mkdir -p "$out"
cd "$out"
case "$mode" in
  charon)
    export RUSTUP_TOOLCHAIN=nightly-2026-11-25
    rev=f981ec142c425fd41aa6b1087112af0cb55c9409
    mkdir charon-src
    git -C "$charon_repo" archive "$rev" | tar -x -C charon-src
    git -C "$charon_repo/crates/minirust" archive c0b555e5b15accc6c1366b1d911a1bfd49c3d9d0 | tar -x -C charon-src/crates/minirust
    cd charon-src/charon
    # The four static method tables contain up to 2107 constructor calls each.
    grep -q 'const MAX_STACK_DEPTH: usize = 1024;' src/utils.rs
    sed -i 's/const MAX_STACK_DEPTH: usize = 1024;/const MAX_STACK_DEPTH: usize = 8192;/' src/utils.rs
    unset CARGO_TARGET_DIR
    cargo build --locked --release --bins
    tool=$PWD/target/release/charon
    export CARGO_TARGET_DIR="$out/target"
    cd "$nv/src/nvidia"
    "$tool" cargo --sysroot default --preset=aeneas --no-code-duplication \
      --error-on-warnings --dest-file="$out/NvCore.llbc" -- --lib
    ;;
  aeneas)
    test -s NvCore.llbc
    mkdir full
    ulimit -s 65536
    aeneas -no-progress-bar -backend lean -split-files -dest full NvCore.llbc
    ;;
  anneal|anneal-extended|anneal-channel)
    export RUSTUP_TOOLCHAIN=nightly-2026-05-31
    sysroot=$(rustc --print sysroot)
    export LD_LIBRARY_PATH="$sysroot/lib:${LD_LIBRARY_PATH:-}"
    rustc --crate-name nv_rs_abi --crate-type rlib --edition 2024 -Cpanic=abort \
      -Zalways-encode-mir "$nv/src/common/abi/src/lib.rs" -o libnv_rs_abi.rlib
    src="$nv/src/nvidia/src"
    files=()
    while IFS= read -r -d '' f; do files+=(--source-file "$f"); done \
      < <(find "$src" -type f \( -name '*.rs' -o -name '*.bin' \) -print0 | sort -z)
    selection=(--select compute::gv100::expected_output)
    if [[ $mode = anneal-extended || $mode = anneal-channel ]]; then
      selection+=(--select compute::gv100::write_pushbuffer
        --select rmapi::control_lookup::bucket --select channels::GpEntry::to_le_bytes
        --select compute::gv100::field --select rmapi::control_lookup::index_by_id)
    fi
    if [[ $mode = anneal-channel ]]; then
      selection+=(--select channels::GpEntry::encode
        --select le::idx::u16 --select le::idx::u32 --select le::idx::u64
        --select le::idx::put_u16 --select le::idx::put_u32 --select le::idx::put_u64)
    fi
    anneal-rustc-capture capture --sysroot "$sysroot" --target x86_64-unknown-linux-gnu \
      --panic abort --overflow-checks --crate-name nv_rs_core --source-root "$src" \
      --crate-root "$src/lib.rs" "${files[@]}" --extern "nv_rs_abi=$out/libnv_rs_abi.rlib" \
      "${selection[@]}" --out-dir "$out/whole-mir"
    ;;
  *) exit 2 ;;
esac
