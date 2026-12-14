# From Rust channel entries to executable Lean

[Channel.lean.gz](Channel.lean.gz) contains the actual output of the patched
Anneal capture on the default nv-rs-core library. This selection adds
`channels::GpEntry::encode` and the six 16-, 32- and 64-bit readers and
writers in `le::idx` to the previous six roots. It includes one additional
reachable function, `channels::method_header`. The encoder is body 6.

## What changed

The encoder checks the last address with `checked_add(...).ok_or(...)?`.
The [patch](../anneal.patch) recognizes the pinned core implementation of
eager `Option::ok_or`. It accepts integer successes and integer, fieldless
enum, boolean or unit errors. Both arguments must be free of drop glue.
The capture tests include refusals for references, drop glue and a boolean
success. The executable semantics validate both argument types, the shape
of the destination and the eager error argument even on success. Symbolic
execution still declines this operation.

[The contract theorem](OkOr.lean) covers all admitted well-typed payloads
and arbitrary incoming memory. It also covers rejection of malformed eager errors. The main theorem proves which Result variant and payload
the operation returns and that the memory is preserved. This relies on
Anneal's representation of Rust values and the correspondence between the
recognized core function and the contract. It does not prove that rustc or
the extractor is correct.

## Differential checks

[The Rust harness](cases.rs) calls the unchanged encoder and prints Lean
statements from its return values. It requires all five error variants to
occur. [The Lean checks](ChannelChecks.lean) start at the captured MIR entry
with a fuel bound of 512. Each uses kernel reduction to check the exact
returned packed word or error and empty caller memory. Cases include
Maxwell, Turing and Hopper, both wait settings, maximum length, the last
aligned address, wraparound, and segment and address window boundaries.
[The results](results.json) include all 15 checks and the artifact hashes. The checks are finite. They do not establish equivalence for arbitrary
encoder inputs or execute a GPU.

Follow the [build instructions](../README.md#replay) to prepare the pinned
checkouts and environment. The parent replay regenerates all three selections.
For only this selection, run the following in Bash from the fork root with
the patched capture binary on PATH and the original nvdriver path in `nv`.

```bash
set -euo pipefail
v=$PWD/verification/nvdriver
t=$v/toolchains
w=$(mktemp -d)
bash "$v/core.sh" "$nv" "$w" anneal-channel
python3 "$t/check_capture.py" "$nv" "$w/whole-mir" --channel
bash "$t/channel/cases.sh" "$nv" | cmp - "$t/channel/ChannelChecks.lean"
```

The parent [Lean check](../check.sh) also runs [check.sh](check.sh)
from the standalone Lake project containing the patched Anneal libraries.
It tests one theorem per Lean process to bound peak memory. The local
run used Lean 4.36.0 on x86-64 Linux.
