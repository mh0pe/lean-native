# What the nvdriver comparison establishes

[Agreement.lean](Agreement.lean) checks three accounts of a single computation.
For every pair of 32-bit inputs, the Aeneas translation returns successfully,
Anneal's captured MIR terminates with that same word, and the arithmetic slice
from LeanNative's PTX lowering produces the same bits in the PTX interpreter.
The result is `seed ^ (index * 0x9e3779b9)` with the product taken modulo 2³².
The joint theorem uses only Lean's `propext`, `Classical.choice` and `Quot.sound`.

The [Rust oracle](https://github.com/nvdriver/nvdriver/blob/c1121e078279c175d18726fef2dbaa60e727ce1a/src/nvidia/src/compute/gv100.rs#L154-L156)
describes the output of an acceptance workload. The
[CUDA source](https://github.com/nvdriver/nvdriver/blob/c1121e078279c175d18726fef2dbaa60e727ce1a/tests/hardware/native_hello.cu)
defines its kernel. The driver also encodes a descriptor, constants, a pushbuffer
and validation rules for the original sm_70 payload. Those functions informed
the output pointer, seed and count interface. The Colab tests loaded freshly
assembled kernels through CUDA. They did not run nvdriver as the Linux driver,
replace its embedded binary, or exercise its hardware submission path.

## Patched translators

[Toolchain changes and replay instructions](toolchains/README.md) cover the
Aeneas and Anneal patches tested against the same unmodified driver. Anneal
now captures [13 selected entries](toolchains/channel/README.md) directly from the original library root.
Aeneas exports the control lookup with a separately linked method table and
the [checked little-endian readers](toolchains/readers/GetChecked.lean).
The reader proofs use explicit models for external operations.
In a [separate preprocessing comparison](toolchains/README.md#whole-default-core-preprocessing),
Aeneas retained 27,913 of 27,913 structured bodies from the
default core library, up from 27,693. This count precedes borrow
checking and Lean export.
Additional proofs check [unsigned widening](toolchains/Widen.lean) and
[eager Option conversion](toolchains/channel/OkOr.lean) in
Anneal's executable semantics. The joint theorem above still concerns only
the oracle. Whole-driver translation remains incomplete.

## Baseline translation and diagnostics with upstream tools

| Input at the pinned revision | Checked result |
|---|---|
| `nv-rs-abi` | Aeneas [ABI model](aeneas/NvAbi.lean) with [mutable iterator and write-back adaptations](model_abi.py). Anneal [captured the length check](anneal/abi/Captured.lean). |
| `nv-rs-core::compute::gv100` | Aeneas [module and reachable code](aeneas/Bindings.lean), including validation, field packing, QMD, constants, pushbuffer and oracle. [Library models](model_gv100.py) cover the specialized operations used here. |
| `expected_output` | [Unmodified Aeneas output](aeneas/ExpectedOutput.lean), [MIR](anneal/Captured.lean), [all-inputs MIR proof](anneal/Universal.lean), [132 concrete checks](anneal/Baseline.lean) and [PTX bridge](aeneas/Bridge.lean). The joint proof does not import the adapted GV100 or ABI files. |
| Default `nv-rs-core` library | [Charon census](census.json) records 27,906 local structured function bodies and 909 external declarations. This count includes generated functions and constant initializers. The 23 local bodies reachable from GV100 are a subset. The ABI adds 125 local bodies in a separate crate. |

The whole default library extraction excludes Linux C integration, tests and
optional features. The generated models typecheck. The hand-written standard
library adaptations are not verified implementations of Rust's standard library.
Charon was given a higher recursion limit for the full core only, and block
duplication was disabled. The 665,981,957-byte intermediate file can be
regenerated with [core.sh](core.sh).

The [unpatched full Aeneas attempt](diagnostics/aeneas-core.json) imported this same file
on a 50 GiB Colab CPU host, then exited with code 2 before emitting any Lean
files. The 2,199 ignored-body messages include failures on outer-loop jumps and
early returns. They count diagnostics, not distinct source functions. Charon's
no-duplication setting introduces forward branches represented by loop exits.
For example, `controls::expand_policy` translated with the ordinary structured
extraction when isolated. A separate run selecting `crate::rmapi::control_lookup`
with the higher recursion limit and ordinary reconstruction still returned
`Unimplemented` in `index_by_id` at lines 25 through 36. The full export also
reported unsupported dynamic traits, lifetime constraints and internal errors.
A full driver equivalence claim would require resolving these failures and
validating the translations against their source semantics.

Unpatched Anneal checks crate-wide constant evaluation even for selected functions.
[Unmodified core diagnostics](diagnostics/anneal-core.json) identify two
references to the static method table. A diagnostic experiment in a temporary
copy using a separate constant advanced to an unsupported `type_name` intrinsic.
No modified driver code enters the proof. The selected MIR was captured using
a minimal crate root around the original compute and channel modules, with the
original sm_70 payload included. [Compute diagnostics](diagnostics/anneal-compute.json)
record seven unsupported obligations for that larger scope with Debug excluded.
[ABI diagnostics](diagnostics/anneal-abi.json) record 48 obligations for a full
crate capture. Selecting the ABI length check separately succeeds.

## Lowering and proof boundary

[Indexed.lean](../../LeanNative/CUDA/Indexed.lean) adds output-only LNIR0 i32
kernels. Variable 0 is the index and variable 1 the scalar argument. Literals and
supported pure operations must bind fresh variables. The [existing map](../../LeanNative/CUDA/MapLower.lean)
uses five instructions for the global index in place of eight. The conversion
of the thread index and `mad.wide.u32` preserve all 64 bits through the guard.
The [Mesa NAK selection](https://github.com/chaotic-cx/mesa-mirror/blob/dbfb907dbf0dcc32f49434c7d4d1ba81876ad280/src/nouveau/compiler/nak/from_nir.rs#L1608-L1622)
and [builder](https://github.com/chaotic-cx/mesa-mirror/blob/dbfb907dbf0dcc32f49434c7d4d1ba81876ad280/src/nouveau/compiler/nak/builder.rs#L493-L528)
provide a source-level comparison for wide multiplication and multiply-add.
Only LLVM and NVCC were used as executable compiler controls.

Use `planIndexed` or `planMap` for a known, valid 1D launch. These functions
select `mad.lo.u32`, an early exit and wide address calculations when
`blocks * threads ≤ 2^32`. They select a wide index for larger padded grids.
A 32-bit count alone is insufficient. Do not launch a specialized kernel
outside the validated bound. Supply enough lanes to cover the count, aligned
and disjoint allocations of sufficient size, and a count fitting the ABI
(u32 for the generator, u64 for map and sum). For dynamic grids use
`indexedModule` or `lowerMapKernel`. Target tags cover sm_70, 75, 80, 86, 89 and 90.

`lowerSum` requires a matching block width from 32 through 1024 in multiples
of 32. Initialize the u32 accumulator. Every lane participates in its warp's
butterfly and inactive lanes contribute zero. Multiple warps share one scratch
word per warp, synchronize once and let the first warp finish. Lane zero makes
one global atomic addition per block.

[IndexedProofs.lean](../../LeanNative/CUDA/IndexedProofs.lean) proves the old
and new wide index slices equal in the evaluator, the bounded prefix's low word,
absence of wrap within the launch bound, aligned in-range word addresses given
valid storage, non-overlap, warp and block sum algebra, and invariance under
permuting atomic contributions. Concrete multi-block interpreter witnesses check
the tail guard. The joint theorem covers the active arithmetic slice with the
predicate discharged. A general theorem for every kernel's memory effects,
barrier scheduling, assembled machine code or the driver remains open.

## Reproduce the baseline

Use the fork root and these exact checkouts. Keep the external projects outside
LeanNative. Its normal build does not depend on Aeneas or Anneal.

| Project | Revision |
|---|---|
| [LeanNative base](https://github.com/Th0rgal/lean-native/commit/68c5de687655c3e12b4c8a2780316d77705b66c2) | `68c5de687655c3e12b4c8a2780316d77705b66c2` |
| [nvdriver](https://github.com/nvdriver/nvdriver/commit/c1121e078279c175d18726fef2dbaa60e727ce1a) | `c1121e078279c175d18726fef2dbaa60e727ce1a` |
| [Aeneas](https://github.com/AeneasVerif/aeneas/commit/b89ab1eb38812ae8d668fae9974bbb92ca3eb37f) | `b89ab1eb38812ae8d668fae9974bbb92ca3eb37f` |
| [Charon](https://github.com/AeneasVerif/charon/commit/f981ec142c425fd41aa6b1087112af0cb55c9409) | `f981ec142c425fd41aa6b1087112af0cb55c9409` |
| [Anneal](https://github.com/google/anneal/commit/1bbb58efb06178df3c90ba2d18126cbae2e75089) | `1bbb58efb06178df3c90ba2d18126cbae2e75089` |

Use x86-64 Linux, the projects' pinned toolchains, and Python 3.11 or newer.
Build the pinned `charon`, `aeneas` and `anneal-rustc-capture` executables
and put them on PATH. Charon uses nightly-2026-11-25. Anneal uses
nightly-2026-05-31 with rustc-dev. Use elan or set LEAN435_BIN and LEAN436_BIN
to the respective bin directories. The second command rechecks the checked-in
translations directly, independently of extraction.

```sh
v=verification/nvdriver
bash "$v/extract.sh" ../nvdriver ../extracted
bash "$v/check.sh" ../aeneas ../anneal
z3 "$v/CUDA_Index_Checks.smt2"
```

The script compares generated files byte for byte. It builds Anneal at 4.35.0
and rebuilds its Lean sources at 4.36.0 for the joint proof. The SMT file is
an additional hand-written check. Z3 returned three unsatisfiable mismatch
queries and two satisfiable negative controls for overflow and a thread-only guard.

For full-library diagnostics initialize Charon's minirust submodule. Allow several
GB of disk and memory. Run the commands independently, since an unsupported
translation returns an error. The full-core LLBC stage is separate from the
working checks above.

```sh
bash "$v/core.sh" ../nvdriver ../extracted charon ../aeneas/charon
python -m pip install ijson==3.6.0
python "$v/census.py" ../extracted/{expected_output,bindings,NvAbi,NvCore}.llbc
bash "$v/core.sh" ../nvdriver ../extracted anneal
bash "$v/core.sh" ../nvdriver ../extracted aeneas
```

See the [Colab results and benchmark instructions](../../benchmarks/cuda/README.md).
