#!/usr/bin/env bash
# Run in the standalone Lake project after building the patched Anneal modules.
# Use separate Lean processes to release kernel reduction caches between groups.
set -euo pipefail
d=$(cd "$(dirname "$0")" && pwd)
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
export LEAN_NUM_THREADS=1
gzip -dc "$d/Channel.lean.gz" >"$w/Channel.lean"
lake env lean --root="$w" -o "$w/Channel.olean" "$w/Channel.lean"
export LEAN_PATH="$(lake env printenv LEAN_PATH):$w"
lake env lean "$d/OkOr.lean"
f=$d/ChannelChecks.lean
n=$(grep -c '^theorem ' "$f")
test "$n" = 15
for ((i=0; i<n; i++)); do
  awk -v start="$i" '
    /^theorem / {n++}
    /^(theorem|#print)/ {if(n<=start||n>start+1) next}
    {print}
  ' "$f" > "$w/Group$i.lean"
  lean -j1 -DElab.async=false -s 65536 "$w/Group$i.lean"
done
