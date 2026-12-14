#!/usr/bin/env bash
# Check the two extended artifacts without executing Rust, the helper scripts
# or a driver. Build the patched Lean library from the pinned checkout.
set -euo pipefail
d=$(cd "$(dirname "$0")" && pwd)
ae=$(realpath "${1:?Aeneas checkout}")
an=$(realpath "${2:?Anneal checkout}")
test "$(git -C "$ae" rev-parse HEAD)" = b89ab1eb38812ae8d668fae9974bbb92ca3eb37f
test "$(git -C "$an" rev-parse HEAD)" = 1bbb58efb06178df3c90ba2d18126cbae2e75089
git -C "$an" apply --reverse --check "$d/anneal.patch"
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
gzip -dc "$d/ControlLookup.lean.gz" >"$w/ControlLookup.lean"
gzip -dc "$d/Extended.lean.gz" >"$w/Extended.lean"
(
  if [[ -n ${LEAN436_BIN:-} ]]; then export PATH="$LEAN436_BIN:$PATH"; fi
  python3 "$d/readers/check.py"
  lean "$d/readers/GetChecked.lean"
  cd "$ae/backends/lean"
  lake build Aeneas
  lake env lean -s 65536 "$w/ControlLookup.lean"
)
cp -r "$an"/trusted/lean/{Trusted,Trusted.lean,lean-toolchain} "$an/theory/Anneal" "$w/"
cp "$d/Widen.lean" "$w/"
cd "$w"
printf 'name = "NvMir"\n[[lean_lib]]\nname = "Trusted"\n[[lean_lib]]\nname = "Anneal"\n' >lakefile.toml
if [[ -n ${LEAN435_BIN:-} ]]; then export PATH="$LEAN435_BIN:$PATH"; fi
lake build Anneal.MirWp Trusted.MirSemantics Trusted.Concurrency Anneal.MirSymExec.V2.Soundness.CoreCalls
lake env lean -o Extended.olean Extended.lean
lake env lean Widen.lean

bash "$d/channel/check.sh"
