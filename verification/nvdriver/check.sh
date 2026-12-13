#!/usr/bin/env bash
# Compile both external Lean projects apart from LeanNative's build and trust graph.
set -euo pipefail
ae=$(realpath "${1:?Aeneas checkout}")
an=$(realpath "${2:?Anneal checkout}")
test "$(git -C "$ae" rev-parse HEAD)" = b89ab1eb38812ae8d668fae9974bbb92ca3eb37f
test "$(git -C "$an" rev-parse HEAD)" = 1bbb58efb06178df3c90ba2d18126cbae2e75089
here=$(cd "$(dirname "$0")" && pwd)
p=$(realpath "$here/../..")
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
if [[ -n ${LEAN436_BIN:-} ]]; then export PATH="$LEAN436_BIN:$PATH"; fi
(cd "$p" && lake build LeanNativeCUDA)
(cd "$ae/backends/lean" && lake build Aeneas)
export LINK_PATH="$w:$p/.lake/build/lib/lean:$p/.lake/packages/lean-sys/.lake/build/lib/lean:$(cd "$ae/backends/lean" && lake env printenv LEAN_PATH)"
(
  export LEAN_PATH="$LINK_PATH"
  cp "$p/lean-toolchain" "$w/"
  cp "$here"/aeneas/*.lean "$w/"
  cd "$w"
  for f in ExpectedOutput Bridge Bindings NvAbi; do lean -o "$f.olean" "$f.lean"; done
)
mkdir "$w/mir"
cd "$w/mir"
cp -r "$an"/trusted/lean/{Trusted,Trusted.lean,lean-toolchain} "$an/theory/Anneal" .
cp "$here"/anneal/*.lean .
printf 'name = "NvMir"\n[[lean_lib]]\nname = "Trusted"\n[[lean_lib]]\nname = "Anneal"\n' >lakefile.toml
check_mir() {
  lake build Trusted.MirSemantics Anneal.MirWp
  lake env lean "$here/anneal/abi/Captured.lean"
  for f in Captured Universal Baseline; do
    lake env lean -o ".lake/build/lib/lean/$f.olean" "$f.lean"
  done
}
(
  if [[ -n ${LEAN435_BIN:-} ]]; then export PATH="$LEAN435_BIN:$PATH"; fi
  check_mir
)
# Rebuild from source to put all three semantics in a single Lean environment.
cd "$w"
mkdir combined
cp -r mir/{Trusted,Trusted.lean,Anneal,lakefile.toml,Captured.lean,Universal.lean,Baseline.lean} combined/
cp "$p/lean-toolchain" "$here/Agreement.lean" combined/
cd combined
check_mir
LEAN_PATH="$PWD/.lake/build/lib/lean:$LINK_PATH" lean Agreement.lean
