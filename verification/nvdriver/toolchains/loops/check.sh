#!/usr/bin/env bash
# Verify the routing of loop exits in Rust and again after LLBC preprocessing.
set -euo pipefail
d=$(cd "$(dirname "$0")" && pwd)
tool=$(realpath "${1:?patched Aeneas binary}")
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
export RUSTUP_TOOLCHAIN=nightly-2026-11-25
export CARGO_TARGET_DIR="$w/target"
cp -r "$d/src" "$d/Cargo.toml" "$w"
cd "$w"
echo '#[path="src/lib.rs"] mod sample; fn main() { sample::check_routes(); }' >main.rs
rustc --edition 2024 -Awarnings main.rs -o driver
./driver
extract() {
  charon cargo --preset=aeneas --sysroot default --error-on-warnings \
    --no-code-duplication --dest-file="$w/$1.llbc" -- --lib
}
run() {
  mkdir "$1"
  "$tool" -backend lean -no-progress-bar -test-units -dest "$1" "$1.llbc"
}
extract unit
run unit
# Changing serializers must preserve both behavior and module names.
charon cargo --preset=aeneas --sysroot default --error-on-warnings \
  --no-code-duplication --format postcard --dest-file="$w/unit.llbc.postcard" -- --lib
mkdir binary
"$tool" -backend lean -no-progress-bar -test-units -dest binary unit.llbc.postcard
diff -r unit binary
# A deliberately wrong oracle must fail. This catches tests being skipped.
sed -i 's/mixed(5, 3, 0) == 4/mixed(5, 3, 0) == 3/' src/lib.rs
extract negative
if run negative >negative.log 2>&1; then
  echo 'Aeneas accepted an incorrect loop result' >&2
  exit 1
fi
grep -q 'Unit test failed (concrete execution)' negative.log || { cat negative.log; exit 1; }

# For sibling loops, routing must preserve the priority of both returns.
cp "$d/sibling.rs" src/lib.rs
echo '#[path="src/lib.rs"] mod sample; fn main() { sample::check_search(); }' >main.rs
rustc --edition 2024 -Awarnings main.rs -o driver
./driver
extract sibling
run sibling
grep -q '^def search ' sibling/Sibling.lean
