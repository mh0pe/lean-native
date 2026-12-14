#!/usr/bin/env bash
# Build the comparison binary in a temporary checkout. Only its per-body
# pipeline is from 2511e2f. Use this binary with -prepasses-only.
set -euo pipefail
ae=$(realpath "${1:?Aeneas checkout}")
out=$(realpath -m "${2:?path for comparison executable}")
d=$(cd "$(dirname "$0")" && pwd)
prior=2511e2f95784a6b7ecddea0939a31337018ed081
test "$(git -C "$ae" rev-parse HEAD)" = b89ab1eb38812ae8d668fae9974bbb92ca3eb37f
test -d "$ae/charon/charon-ml"
test ! -e "$out"
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
git -C "$ae" archive HEAD src | tar -xf - -C "$w"
ln -s "$ae/charon" "$w/charon"
cd "$w"
git apply --exclude=src/PrePasses.ml "$d/aeneas.patch"
git -C "$d" show "$prior:verification/nvdriver/toolchains/aeneas.patch" |
  git apply --include=src/PrePasses.ml -
git apply "$d/instrument-prior.patch"
cd src
dune build -j 2 --build-dir "$w/build" main.exe
cp "$w/build/default/main.exe" "$out"
