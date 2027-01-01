# MetaGPU ABI Foundation (Opt-In `LeanNativeMetaGPU`)

**Base:** `lfglabs-dev/lean-native` `origin/main` at `4dadbdba3e21bd83c6076460edd89a6e03bf12d1`.

**Covered files:** `LeanNative/MetaGPU/Types.lean` (packed encodings, tags, backend descriptors, and `MGPU0002` constants),
`LeanNative/MetaGPU/Interfaces.lean` (arena/cache/VM data structures and 19 typed subsystem contracts),
root module `LeanNative/MetaGPU.lean` (6 kernel-proved ABI theorems),
`LeanNative/Tests/MetaGPUABITests.lean` (compile-time `#check` and `#print axioms` lock),
`LeanNativeTests.lean` (imports `LeanNative.Tests.MetaGPUABITests`),
and the opt-in `LeanNativeMetaGPU` library registration in `lakefile.lean`.

**Porting notes:** `ReducibilityHint` names its constructors `opaqueHint`, `abbrevHint`, and `regular`
(with default `.opaqueHint` on `PackedConstInfo.reducibility`) to avoid the bare `opaque` token under
`lean-native lint`. `GpuDeviceResult` derives `Inhabited` only (matching `GpuDeviceImage`) without
introducing an orphan `Repr ByteArray` instance.

## Scope

Opt-in ABI and module-contract foundation for a GPU-oriented `MetaM` proof engine, compiled with
`warningAsError := true` and `autoImplicit := false`. No core `LeanNative` module imports it, and
`LeanNativeMetaGPU` is excluded from default build targets.

* **Packed 32/30/64/128-bit value layouts:** `ArenaRef` (bit 31 = local, `0xFFFFFFFF` = none),
  `LevelRef` (30-bit, bit 29 = local, `0x3FFFFFFF` = none), `PackedLevel` (`4 + 30 + 30` bits over
  6 `LevelTag`s), `PackedExpr` (`4 + 4 + 8 + 16 + 32 + 32 + 32` bits over 12 `ExprTag`s),
  `BinderKind`, `TransparencyMode`, `MetaTrapOp` (`0..13`), `VmYieldKind`, `PackedFlatOp`
  (`8 + 8 + 16 + 16 + 16 + 32 + 32` bits), and `GpuBackendKind`.
* **Frozen `MGPU0002` binary layout (`namespace MgpuABI`):**
  * Magic `0x4D47505530303032`, version `2`, header `128` bytes (offsets `0..84`, flags bits `0..3`).
  * Section directory at offset `128`: `12` sections (`0..11`) of `16` bytes each (`payloadStartOffset = 320`).
  * Sections: `levels`, `exprs`, `extra`, `consts`, `recRules`, `discrTiles` (`48 * 32` bytes/tile),
    `classInsts`, `bytecodeFns`, `bytecodeOps`, `bytecodeAux` (`16` special-name slots), `jobSlabs`, and `rpcRing` (`256` bytes/slot).
  * `PackedFlatOp` opcodes `0..17` and `VmVal` binary tags `0..5`.
  * Fixed per-job slab (`jobSlabBytes = 74752`, 16-byte aligned) spanning `jobHeaderBytes` (`128`),
    `exprLo`/`exprHi` (`1024 * 8` each), `levels` (`256 * 8`), `extra` (`1024 * 4`),
    `mvars` (`128 * 32`), `lmvars` (`64 * 4`), `trail` (`512 * 8`), `lctx` (`128 * 16`),
    `regs` (`256 * 16`), `frames` (`32 * 16`), `heap` (`256 * 144`), and `rpcWitness` (`16 * 8`).
* **19 decoupled subsystem contracts:**
  * Core (13): `EnvExporterOps`, `ArenaOps`, `DiscrOps`, `WarpProbePtxOps`, `WarpQueuePtxOps`,
    `WhnfOps`, `KernelReplayOps`, `BytecodeIngestOps`, `HostRpcOps`, `DefEqOps`, `BytecodeVmOps`,
    `CoreTacticOps`, `WarpSchedulerOps`.
  * Phase 2 (6): `SynthInstanceOps`, `MetaABIIngestOps`, `DeviceBufferOps`, `MegaKernelEmitOps`,
    `CudaDriverOps`, `ExtendedPtxOps`.

## Boundary

### Kernel-proved (6 ABI theorems in `LeanNative/MetaGPU.lean`)

| Theorem | Statement summary | Axioms |
| :--- | :--- | :--- |
| `levelTag_roundtrip_and_invalid_rejected` | `∀ t : LevelTag`, `ofUInt64? t.toUInt64 = some t`; `6` and `15` return `none` | none |
| `exprTag_roundtrip_and_invalid_rejected` | `∀ t : ExprTag`, `ofUInt64? t.toUInt64 = some t`; `12` and `15` return `none` | none |
| `metaTrapOp_roundtrip_and_invalid_rejected` | `∀ op : MetaTrapOp`, `ofUInt8? op.toUInt8 = some op`; `14` and `255` return `none` | none |
| `packedExpr_bitfield_isolation_witness` | Max-mask and asymmetric `PackedExpr.pack` round-trips across all 7 bitfields with `subKind` overflow masking (`0xFF -> 0xF`) | `[propext, Classical.choice, Quot.sound]` |
| `packedFlatOp_bitfield_isolation_witness` | Max-mask and asymmetric `PackedFlatOp.pack` round-trips across all 7 bitfields | `[propext, Classical.choice, Quot.sound]` |
| `mgpuABI_layout_alignment_and_slab_bounds` | `payloadStartOffset = 320`, directory sum consistency, `jobSlabBytes = 74752`, `% 16 = 0`, and strictly ordered slab bounds | none |

No `sorry`, `admit`, `sorryAx`, `native_decide`, `ofReduceBool`, `ofReduceNat`, `trustCompiler`,
`bv_decide`, `partial`, `unsafe`, `axiom`, `opaque`, `extern`, `implemented_by`, `panic`, or `unreachable!`
appears in any covered file.

### External to the proof (not claimed)

* No GPU kernel, PTX emission, host driver, bytecode VM, `MetaM` reducer, or kernel-replay engine is
  implemented or verified in this PR; this PR freezes only the ABI types, binary constants, and contract records.
* `LeanNative.MetaGPU.Interfaces` references `LeanNative.IR.LNIR0`, `LeanNative.CUDA.Syntax`, and
  `LeanNative.CUDA.Eval` types as contract fields without claiming soundness of external CUDA/hardware execution.
* `ArenaRef`/`LevelRef` runtime bounds enforcement, cross-buffer isolation, and `WhnfCache` invalidation are
  tested outside this foundation crate and proved in later units.

## Reproduction

```bash
LEAN_STACK_SIZE_KB=65536 MIMALLOC_ARENA_RESERVE=64MiB LEAN_NUM_THREADS=2 lake build LeanNativeMetaGPU LeanNative.Tests.MetaGPUABITests
./.lake/build/bin/lean-native lint --json
python3 scripts/ci_classify.py --self-test
python3 -B site/build_site.py --check
LEAN_NUM_THREADS=2 turbo-lean --json audit-spec --config turbo-lean.toml --no-auto-worktree-link --no-daemon --no-telemetry LeanNative/MetaGPU/Types.lean LeanNative/MetaGPU/Interfaces.lean LeanNative/MetaGPU.lean LeanNative/Tests/MetaGPUABITests.lean
```

Measured on Lean `v4.37.1`: `lake build LeanNativeMetaGPU LeanNative.Tests.MetaGPUABITests` exits `0`
(30 jobs, zero warnings under `warningAsError := true`); `lean-native lint --json` reports
`"ok":true,"finding_count":0`; `turbo-lean audit-spec` reports `6` of `6` specifications tight with
`0` vacuous, `0` trivial, `0` stubs, and `0` shadowed constants.
