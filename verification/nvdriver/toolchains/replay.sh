#!/usr/bin/env bash
# Compare both Charon reconstruction modes on the same unmodified driver.
set -euo pipefail
export LC_ALL=C
v=$(cd "$(dirname "$0")/.." && pwd)
nv=$(realpath "${1:?nvdriver checkout}")
out=$(realpath -m "${2:?new output directory}")
old=$(realpath "${3:?unpatched Aeneas binary}")
new=$(realpath "${4:?patched Aeneas binary}")
test -x "$old" && test -x "$new"
test "$(git -C "$nv" rev-parse HEAD)" = c1121e078279c175d18726fef2dbaa60e727ce1a
git -C "$nv" diff --quiet HEAD -- src
mkdir "$out"
export CARGO_TARGET_DIR="$out/target"
export RUSTUP_TOOLCHAIN=nightly-2026-11-25
charon_bin=$(command -v charon)
cd "$nv/src/nvidia"
ulimit -s 65536

extract() {
  local module=$1 mode=$2 key=${1##*::}
  shift 2
  mkdir -p "$out/$mode"
  "$charon_bin" cargo --preset=aeneas --sysroot default --error-on-warnings \
    --start-from "crate::$module" --dest-file="$out/$mode/$key.llbc" "$@" -- --lib \
    >"$out/$mode/$key.charon.log" 2>&1
}

translate() (
  local tool=$1 mode=$2 key=$3 version=$4
  cd "$out/$mode"
  mkdir -p "$version/$key"
  "$tool" -print-error-emitters -no-progress-bar -backend lean \
    -dest "$version/$key" "$key.llbc" >"$version/$key.log" 2>&1
)

for module in compute::gv100 channels controls::expand_policy note::translated mmu::fault_decode controls le; do
  key=${module##*::}
  extract "$module" shared --no-code-duplication
  before=0
  translate "$old" shared "$key" old || before=$?
  if [[ "$key" == controls ]]; then
    test "$before" = 2
    grep -q 'Fatal error: exception Failure("nth")' "$out/shared/old/$key.log"
  else
    test "$before" = 1
  fi
  grep -q 'Ignoring the body' "$out/shared/old/$key.log"
  after=0
  translate "$new" shared "$key" new || after=$?
  if grep -q 'Ignoring the body' "$out/shared/new/$key.log"; then
    echo "forward-join regression in $module" >&2
    exit 1
  fi
  case "$key" in
    le)
      # Record the known failure. Do not count partial Lean as a translation.
      test "$after" = 1
      grep -q 'set as non-endable' "$out/shared/new/$key.log"
      if grep -q 'Could not translate the function signature' "$out/shared/new/$key.log"; then
        echo 'le signature regression' >&2
        exit 1
      fi
      ;;
    controls)
      test "$after" = 0
      grep -Eq '^def controls[.]fill_policy_query( |$)' "$out/shared/new/$key/Controls.lean"
      ;;
    *)
      test "$after" = 0
      extract "$module" ordinary
      translate "$old" ordinary "$key" old
      diff -r "$out/ordinary/old/$key" "$out/shared/new/$key"
      ;;
  esac
  printf '%s old=%s new=%s\n' "$module" "$before" "$after"
done

# Exercise the higher-order readers separately from the failing writer.
extract le::get shared --no-code-duplication
translate "$new" shared get new
python3 "$v/toolchains/readers/check.py" "$out/shared/new/get/Get.lean"
mkdir -p "$out/compact"
"$charon_bin" cargo --preset=aeneas --sysroot default --error-on-warnings \
  --start-from crate::le::get --no-code-duplication --format postcard \
  --dest-file="$out/compact/get.llbc.postcard" -- --lib
"$new" -no-progress-bar -backend lean -dest "$out/compact" "$out/compact/get.llbc.postcard"
python3 "$v/toolchains/readers/check.py" "$out/compact/Get.lean"
(
  if [[ -n ${LEAN436_BIN:-} ]]; then export PATH="$LEAN436_BIN:$PATH"; fi
  cd "$v/toolchains/readers"
  bash native.sh "$nv"
)
bash "$v/toolchains/loops/check.sh" "$new"

# The translation still has borrow-analysis failures after preprocessing.
extract gpu::base_post_load shared --no-code-duplication
"$new" -backend lean -prepasses-only -no-progress-bar \
  "$out/shared/base_post_load.llbc" >"$out/shared/prepasses.log" 2>&1
grep -Fq 'structured=60->60 errors=0->0 other=80->80' "$out/shared/prepasses.log"

# Early returns in the first of two consecutive search loops.
extract hypervisor shared --no-code-duplication
"$new" -backend lean -prepasses-only -no-progress-bar \
  "$out/shared/hypervisor.llbc" >"$out/shared/hypervisor.log" 2>&1
grep -Fq 'structured=137->137 errors=0->0 other=118->118' "$out/shared/hypervisor.log"

# Isolate the fixed point over the slots array from the cost of translating
# all 2,107 initializers. The table is an external dependency of this check.
extract rmapi::control_lookup lookup --opaque crate::rmapi::control_table::METHODS
translate "$new" lookup control_lookup new
grep -Eq '^def rmapi[.]control_lookup[.]index_by_id( |$)' "$out/lookup/new/control_lookup/ControlLookup.lean"

python3 "$v/model_gv100.py" "$out/shared/new/gv100/Gv100.lean" "$out/Bindings.lean"
cmp "$v/aeneas/Bindings.lean" "$out/Bindings.lean"
bash "$v/core.sh" "$nv" "$out/anneal" anneal
cmp "$v/anneal/Captured.lean" "$out/anneal/whole-mir/Captured.lean"
echo 'GV100 model and proof input match.'

python3 "$v/toolchains/model_lookup.py" "$nv/src/nvidia/src/rmapi/control_table.rs" \
  "$out/lookup/new/control_lookup/ControlLookup.lean" "$out/ControlLookup.lean"
gzip -dc "$v/toolchains/ControlLookup.lean.gz" | cmp - "$out/ControlLookup.lean"
bash "$v/core.sh" "$nv" "$out/extended" anneal-extended
python3 "$v/toolchains/check_capture.py" "$nv" "$out/extended/whole-mir"

bash "$v/core.sh" "$nv" "$out/channel" anneal-channel
python3 "$v/toolchains/check_capture.py" "$nv" "$out/channel/whole-mir" --channel
bash "$v/toolchains/channel/cases.sh" "$nv" | cmp - "$v/toolchains/channel/ChannelChecks.lean"
