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

### Current changes

[The new run](update.json) compares the current patch with the first patch
at 2511e2f on matching LLBC inputs. All figures in this section are local
x86-64 CPU results. Later tables marked first run describe earlier tests.

**Function items.** When a Rust function is passed as a value to a
fallible Fn trait, the translator now builds a lambda returning `ok`
for a pure function. The lambda binds the declared arguments, so returning
a function does not add an argument. Calls already in the result type keep
their effect. Unsupported backward effects still fail. The printer groups
function-valued inputs to preserve their arity in Lean.

The three failed signatures in `le::get` now export. The [raw file](readers/Get.lean)
still has seven external declarations. [The standalone proof](readers/GetChecked.lean)
supplies models for those declarations and for imported operations. It uses
lists for slices, length-indexed lists for arrays, naturals for offsets,
and unsigned machine words for values. The [comparison](readers/check.py)
pins the export and checks that only three usize literal suffixes change
in the four local definitions. Lean 4.36.0 proves that each of the three
readers returns the decoded word exactly when the complete field fits,
and `none` otherwise. The three theorems depend on `propext` and
`Quot.sound`. The [native harness](readers/native.sh) checks 198 Rust results
from prefixes of a fixed ten-byte buffer. Some offsets repeat. These proofs
assume the external models and the correctness of the translation.

The enclosing `le` selection still fails on the mutable borrowing closure
in `le::set::array`. Its generated closure has no implementation. Both
branches of the partial writer call `get_mut_back` with the same argument
without using the value to be stored. We exclude this output from proof inputs.
A fix must account for write-back through `and_then` on every successful
store, in addition to resolving the closure's input and output lifetimes.

**Control flow.** Nonlocal breaks, continues and returns are routed through
the intervening loops from the inside out. A single destination with no
normal exit needs no flag. For multiple destinations each extra flag starts
false and is set only immediately before leaving that loop. An additional
private variable carries integer and boolean return values through joins
where another path leaves the return slot uninitialized. Its default cannot
be selected by the return arm. The pass skips malformed jumps and inline
assembly. A join between a mutable loan and a partially moved value now asks
the borrow checker to end the loan before retrying.

The concrete interpreter used to evaluate the operand of an assertion twice
and evaluate inequality as equality. [The regression](loops/check.sh)
checks nine outcomes in native Rust and Aeneas, then deliberately changes
an expected result and requires the interpreter to reject it. The same
fixture also covers passing a pure function to `Option::map`.

If copying a loop continuation would strand a return in a later loop,
the translator retries once from the original body with explicit exit
routing. [Two consecutive searches](loops/sibling.rs) exercise four more
native and interpreted cases. They include a match in both loops, a match
only in the second, exhaustion and empty inputs. This also fixes two
lost bodies in `hypervisor`, where preprocessing retains 137 of 137.

In `gpu::base_post_load`, preprocessing now preserves 60 of 60 structured
bodies. The previous patch preserved 57. The first two later failures in
`remove_p2p_caps` and `set_p2p_caps` involve uninitialized values during
symbolic execution. That separate translation timed out after 440 seconds
with two reported body failures and no Lean files.

### Whole default core preprocessing

Both runs used the same 93,266,959-byte Postcard input and the same
measurement code. The [run record](update.json) includes the input hash.
The [list of previously dropped bodies](previously-dropped.tsv) gives
the source location and original diagnostic for each of the 220 cases.
The diagnostic counts structured bodies after array and anonymous
constant preparation, so its denominator differs from the earlier raw
Charon census. It counts generated functions as well as source functions.

| Per-body passes on `nv-rs-core` | Prior patch | Current patch |
|---|---:|---:|
| Structured input | 27,913 | 27,913 |
| Structured bodies retained | 27,693 | 27,913 |
| Bodies replaced with errors | 220 | 0 |
| Other declarations | 893 | 893 |

The `-prepasses-only` mode runs the same per-function passes as normal
translation, counts each result and then releases it. It stops before
declaration-wide cleanup, borrow checking and Lean export. Any body
error causes a failing exit. Preserving bodies does not establish
translation success or semantic equivalence.

Ordinary translation also accepts `.llbc.postcard`. It strips the transport
suffix before deriving the module name. The loop fixture and checked
readers exported byte-identical Lean files with JSON and Postcard.

To compare the body passes after the [replay setup](#replay), run the
following from a fork checkout with commit `2511e2f` available. The
[comparison build](prior-prepasses.sh) instruments the previous
`PrePasses.ml` with the same reporting code as the current patch. Other
files, including the loader, use the current patch. The final command
expects a failing exit for the 220 errors.

```bash
bash "$t/prior-prepasses.sh" "$ae" "$work/prior-passes"
bash "$t/preprocess.sh" "$nv" "$work/measurement" "$work/aeneas"
ulimit -s 65536
rc=0
OCAMLRUNPARAM=o=20 "$work/prior-passes" -no-progress-bar -backend lean \
  -prepasses-only "$work/measurement/NvCore.llbc.postcard" || rc=$?
test "$rc" = 1
```

### First-run regression cases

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

### First whole default core run on Colab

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
In that run, failures included nested control flow, dynamic trait types,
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

The local update passed 219 library tests, two atomic pointee tests and
280 typed-capture tests. It rechecked the single-root oracle theorem,
its 132 examples, both extended captures and [15 native encoder
comparisons](channel/results.json). No CUDA timing changed in this update.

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
