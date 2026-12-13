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
(
  export LEAN_PATH="$w:$p/.lake/build/lib/lean:$p/.lake/packages/lean-sys/.lake/build/lib/lean:$(cd "$ae/backends/lean" && lake env printenv LEAN_PATH)"
  cp "$p/lean-toolchain" "$w/"
  cp "$here"/aeneas/*.lean "$w/"
  cd "$w"
  for f in ExpectedOutput Bridge Bindings NvAbi; do lean -o "$f.olean" "$f.lean"; done
)
mkdir "$w/mir"
if [[ -n ${LEAN435_BIN:-} ]]; then export PATH="$LEAN435_BIN:$PATH"; fi
cd "$w/mir"
cp -r "$an"/trusted/lean/{Trusted,Trusted.lean,lean-toolchain} "$an/theory/Anneal" .
cp "$here"/anneal/*.lean .
printf 'name = "NvMir"\n[[lean_lib]]\nname = "Trusted"\n[[lean_lib]]\nname = "Anneal"\n' >lakefile.toml
lake build Trusted.MirSemantics Anneal.MirWp
lake env lean -o .lake/build/lib/lean/Captured.olean Captured.lean
lake env lean Baseline.lean
