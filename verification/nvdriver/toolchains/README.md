# Translating nvdriver with patched Aeneas and Anneal

These are experimental downstream patches against the [pinned upstream
commits](../README.md#reproduce-the-baseline). They leave the nvdriver source
unchanged. [First-run results and hashes](results.json) describe the patches at
[2511e2f](https://github.com/mh0pe/lean-native/tree/2511e2f95784a6b7ecddea0939a31337018ed081/verification/nvdriver/toolchains). Neither tool has completed a translation of the entire driver.

## Aeneas

[The patch](aeneas.patch) recognizes Charon forward joins in normal and unwind
paths. With `--no-code-duplication`, a forward jump can look like a break out
of a loop with no back edge. The pass copies the continuation at the jump
depth, renumbers retained jumps and refreshes block and statement IDs. A
65,536-step expansion bound and unsupported cases return the original body
to the standard pipeline. This leaves diagnostics visible.

A shared loan blocking a mutable loop join can now go through the existing
checked loan-ending path. If a speculative join leaves markers behind,
translation can retry the branches separately. Required joins still fail on
leftover markers. Effect analysis continues with later declarations after a
mixed group. A failed method translation preserves the error while allowing
independent methods to run.

### Regression cases

These seven selections overlap. Each row uses identical LLBC for its two
translator runs. The last column compares against a separate extraction
with ordinary Charon reconstruction and upstream Aeneas where available.

| Selection | Upstream exit | Patched exit | Additional check |
|---|---:|---:|---|
| `compute::gv100` | 1 | 0 | Identical Lean files and existing adapted GV100 proof input |
| `channels` | 1 | 0 | Identical Lean files |
| `controls::expand_policy` | 1 | 0 | Identical Lean files |
| `note::translated` | 1 | 0 | Identical Lean files |
| `mmu::fault_decode` | 1 | 0 | Identical Lean files |
| `controls` | 2 | 0 | Replaces the `Failure("nth")` crash with an export including `fill_policy_query`. The external `Step` model still needs work. |
| `le` | 1 | 1 | Forward joins pass. The `FnOnce` effect mismatch and borrow abstraction remain unresolved. |

All 11 ignored-body messages across these cases disappeared. An export can
still require external library definitions before Lean can check it.
The file comparisons cover those exact selections only.

### Control lookup

The previously failing `rmapi::control_lookup::index_by_id` exports with
`--opaque crate::rmapi::control_table::METHODS`. Directly translating all
initializers exceeded a six-minute trial. [The linker](model_lookup.py)
checks both input hashes, validates all 2,107 six-word constructors in order,
packs each row and supplies a checked `usize::next_power_of_two` model.
Lean 4.36.0 checked [the resulting file](ControlLookup.lean.gz) with a
64 MiB stack. The linked file has no local axioms or proof placeholders.
The table adapter and standard library model are trusted inputs. This check
does not establish lookup correctness or equivalence to the MIR program.

### Whole default core on Colab

Both runs read the same 665,981,957-byte Charon file. Counts are message
occurrences. Several can refer to one function and some are cascading errors.

| Stage or diagnostic | Upstream | Patched |
|---|---:|---:|
| Ignored bodies during preprocessing | 2,199 | 220 |
| Break to outer loop | 1,937 | 91 |
| Continue to outer loop | 230 | 34 |
| Return inside nested loop | 0 | 70 |
| Other early return inside loop | 32 | 25 |
| Failed signature translation | 24,063 | 97 |
| Whole-core Lean files written | 0 | 0 |

Upstream exited with an uncaught `CFailure`. The patched run reached body
translation. We stopped it after 18 minutes 21 seconds at 35.0 GiB resident
memory on a shared 50 GiB host. It had reported 236 failed body translations
by then. That count is a lower bound. The two executions stopped at different
stages, so there is no defensible percentage of functions translated.
Remaining failures include real nested control flow, dynamic trait types,
lifetime constraints and borrow analysis.

## Anneal

[The patch](anneal.patch) keeps the crate-wide constant evaluation audit.
It admits initialized, immutable, nonempty local arrays only through the
read-only data checks with a known initializer and transitive audit. For
post-analysis queries of the core `type_name` inline constant it checks
the actual bytes for `u8`, `u16`, `u32`, `u64`, `u128` and `usize`.
One bad instance disqualifies that root. Other contexts remain restricted.

Unsigned `From` requires an authenticated core implementation with the
expected single-block MIR cast and strict widening. [The Lean
proof](Widen.lean) shows that the new executable contract agrees with
`evalIntToIntCast` and preserves arbitrary memory, for every allowed pair
of widths and every 128-bit carrier. It depends on `propext` and `Quot.sound`.
The symbolic executor declines this operation. The theorem does not verify
rustc, the extractor or the choice of contract. The patch changes trusted
code and has not been qualified as an upstream trusted release.

[The generated program](Extended.lean.gz) starts at the real `lib.rs` with
434 input files. Its six selected entries are `channels::GpEntry::to_le_bytes`,
`compute::gv100::{field,write_pushbuffer,expected_output}` and
`rmapi::control_lookup::{bucket,index_by_id}`. The seventh body is
`channels::method_header`. The census includes 83,307 records of various
kinds. The seven bodies are the reachable closure of this selection.

The writer shares immutable byte lists in chunks of at most 128 bytes,
preserving the surrounding operands. The JSON program was unchanged, while
Lean source shrank from 4,200,280 to 2,137,934 bytes. The latter compiled
with default Lean 4.35.0 settings on Colab. [The checker](check_capture.py)
compares both table references in MIR and Lean with all 50,568 source bytes
and compares the oracle body to its single-entry version. The separate
single-entry capture matches the original joint proof input byte for byte.

In the first run, the selected Rust suites passed 219 library tests, 2 atomic pointee tests
and 279 typed-capture tests. The patched Lean semantics and the existing
[agreement proof](../Agreement.lean) also passed on Colab. That proof still
covers the single-entry oracle and active PTX arithmetic. The seven-body
program has been typechecked.

### Channel encoding

The [expanded selection](channel/README.md) captures 13 roots and 14 bodies,
including `channels::GpEntry::encode`. The [new theorem](channel/OkOr.lean)
proves the executable semantics of the admitted `Option::ok_or` contract.
[Concrete executions](channel/ChannelChecks.lean) compare the encoder's
captured MIR with Rust. Remaining obstacles include mutable slice iterators,
`Option::map` and `and_then` with a mutable borrowing closure.

## Replay

Start in the LeanNative fork with clean sibling checkouts at the linked
pins. Initialize Aeneas's Charon dependencies including minirust, install
the pinned OCaml dependencies and Rust components including rustc-dev, and
use elan for both Lean versions. The commands below use Bash on x86-64
Linux. The first step saves both translators so that the regression script
can compare their outputs.

```bash
set -euo pipefail
v=$PWD/verification/nvdriver
t=$v/toolchains
ae=$(realpath ../aeneas)
an=$(realpath ../anneal)
nv=$(realpath ../nvdriver)
work=$(mktemp -d)
(cd "$ae/src" && dune build --build-dir "$work/build" main.exe)
cp "$work/build/default/main.exe" "$work/upstream"
git -C "$ae" apply "$t/aeneas.patch"
(cd "$ae/src" && dune build --build-dir "$work/build" main.exe)
cp "$work/build/default/main.exe" "$work/aeneas"
git -C "$an" apply "$t/anneal.patch"
(
  cd "$an"
  export RUSTUP_TOOLCHAIN=nightly-2026-05-31
  sysroot=$(rustc --print sysroot)
  export LD_LIBRARY_PATH="$sysroot/lib:${LD_LIBRARY_PATH:-}"
  export RUSTFLAGS="-Lnative=$sysroot/lib"
  export ANNEAL_TEST_RUST_SYSROOT="$sysroot"
  cargo build --locked -p anneal-rustc-capture
  cargo test --locked -p anneal-rustc-capture --lib
  cargo test --locked -p anneal-rustc-capture-tests --test atomic_pointee_capture --test typed_capture
)
bash "$t/check.sh" "$ae" "$an"
bash "$v/check.sh" "$ae" "$an"
```

The two checks use the committed Lean artifacts. To regenerate them,
use the Charon build from [core.sh](../core.sh), which raises the recursion
limit from 1,024 to 8,192. The first command also regenerates the large
whole-core LLBC file. Set `charon_repo` to the pinned Charon checkout if
it is located elsewhere.

```bash
charon_repo=$ae/charon
bash "$v/core.sh" "$nv" "$work/core" charon "$charon_repo"
export PATH="$work/core/charon-src/charon/target/release:$an/target/debug:$work:$PATH"
bash "$t/replay.sh" "$nv" "$work/replay" "$work/upstream" "$work/aeneas"
```

To regenerate only the extended MIR capture after building Anneal, use
`bash "$v/core.sh" "$nv" "$work/mir" anneal-extended` with the capture
binary on PATH, followed by
`python3 "$t/check_capture.py" "$nv" "$work/mir/whole-mir"`.
For the separate, memory-intensive whole-core diagnostic, run
`bash "$v/core.sh" "$nv" "$work/core" aeneas`. Expect errors at this revision.
