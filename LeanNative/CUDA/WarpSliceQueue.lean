import LeanNative.CUDA.Syntax
import LeanNative.CUDA.Eval

/-!
# Verified PTX 8.0 Coalesced Slice Equality/Copy & Multi-CTA Work-Stealing Queue Kernels

Models two PTX 8.0 (`sm_70`) kernels directly over `LeanNative.CUDA.evalPTXKernel`:
1. `sliceEqCopyKernel`: 32-lane warp-coalesced 64-bit slice equality reduction (via `xor.b64`,
   `movUnpack2x32`, `or.b32`, and 5 butterfly `shfl.sync.bfly.b32` rounds) with predicated
   `.shared .align 8 .b64 smem[32]` staged copy surrounding an unpredicated uniform `bar.sync 0`.
2. `bucketClaimKernel`: multi-CTA work-stealing queue claim kernel using lane-0 predicated
   `atom.global.add.u32`, race-free 5-round `shfl.sync.bfly.b32` warp broadcast, and unsigned
   exhaustion clamping to `0xFFFFFFFF`.
-/

namespace LeanNative.CUDA.WarpSliceQueue

open LeanNative.CUDA

/-- Number of lanes per warp and 64-bit words per coalesced slice. -/
def warpSliceWords : Nat := 32

/-- Sentinel written by `bucketClaimKernel` when a claimed ticket meets or exceeds `queue_len`. -/
def queueExhaustedSentinel : UInt32 := 0xFFFFFFFF

/-- Default per-CTA execution step fuel for the warp slice and queue kernels. -/
def defaultKernelFuelPerCTA : Nat := 4096

/-- Format a non-`ok` `PTXOutcome` into a diagnostic error string. -/
def formatPTXError {α : Type} : PTXOutcome α → String
  | .ok _ => "unexpected ok outcome"
  | .divisionByZero => "PTX divisionByZero"
  | .signedDivOverflow => "PTX signedDivOverflow"
  | .misalignedAccess sp addr w =>
    s!"PTX misalignedAccess (space={ppStateSpace sp}, addr={addr}, width={w})"
  | .readOnlyWrite sp addr =>
    s!"PTX readOnlyWrite (space={ppStateSpace sp}, addr={addr})"
  | .dataRace sp addr =>
    s!"PTX dataRace (space={ppStateSpace sp}, addr={addr})"
  | .unsupportedFloatOp msg => s!"PTX unsupportedFloatOp: {msg}"
  | .barrierDivergence bid => s!"PTX barrierDivergence (barrier={bid})"
  | .outOfBoundsLoad sp addr =>
    s!"PTX outOfBoundsLoad (space={ppStateSpace sp}, addr={addr})"
  | .outOfBoundsStore sp addr =>
    s!"PTX outOfBoundsStore (space={ppStateSpace sp}, addr={addr})"
  | .unboundParam p => s!"PTX unboundParam: {p}"
  | .unboundPred p => s!"PTX unboundPred: {p}"
  | .unboundReg r => s!"PTX unboundReg: {r}"
  | .typeMismatch msg => s!"PTX typeMismatch: {msg}"
  | .unboundLabel lbl => s!"PTX unboundLabel: {lbl}"
  | .invalidOperand msg => s!"PTX invalidOperand: {msg}"
  | .fuelExhausted => "PTX fuelExhausted"

/-- Single-warp (`gridDim.x = 1, blockDim.x = 32`) PTX 8.0 kernel comparing two 32-word 64-bit
    slices and optionally staging `lhs` into `dst` via `.shared .align 8 .b64 smem[32]`.
    All 32 lanes hit `bar.sync 0` unconditionally even when `do_copy == 0`. -/
def sliceEqCopyKernel : PTXKernel :=
  { name := "warp_slice_eq_copy"
    params :=
      [ { ty := .u64, name := "lhs_ptr" },
        { ty := .u64, name := "rhs_ptr" },
        { ty := .u64, name := "dst_ptr" },
        { ty := .u64, name := "out_eq_ptr" },
        { ty := .u32, name := "do_copy" } ]
    sharedDecls :=
      [ { align := 8, elemTy := .b64, name := "smem", count := 32 } ]
    regDecls :=
      [ { ty := .pred, prefixName := "%p", count := 2 },
        { ty := .u32, prefixName := "%r", count := 2 },
        { ty := .b32, prefixName := "%rb", count := 3 },
        { ty := .u64, prefixName := "%rd", count := 9 },
        { ty := .b64, prefixName := "%rdb", count := 4 } ]
    body :=
      [ .instr none (.ldParam .u64 "%rd0" "lhs_ptr"),
        .instr none (.ldParam .u64 "%rd1" "rhs_ptr"),
        .instr none (.ldParam .u64 "%rd2" "dst_ptr"),
        .instr none (.ldParam .u64 "%rd3" "out_eq_ptr"),
        .instr none (.ldParam .u32 "%r1" "do_copy"),
        .instr none (.mov .u32 "%r0" (.sreg .tidX)),
        .instr none (.setp .eq .u32 "%p0" (.reg "%r0") (.immU64 0#64)),
        .instr none (.setp .ne .u32 "%p1" (.reg "%r1") (.immU64 0#64)),
        .instr none (.mul .wide .u32 "%rd4" (.reg "%r0") (.immU64 8#64)),
        .instr none (.add .none .u64 "%rd5" (.reg "%rd0") (.reg "%rd4")),
        .instr none (.add .none .u64 "%rd6" (.reg "%rd1") (.reg "%rd4")),
        .instr none (.add .none .u64 "%rd7" (.reg "%rd2") (.reg "%rd4")),
        .instr none (.add .none .u64 "%rd8" (.sym "smem") (.reg "%rd4")),
        .instr none (.ldGlobal .b64 "%rdb0" (.regOffset "%rd5" 0)),
        .instr none (.ldGlobal .b64 "%rdb1" (.regOffset "%rd6" 0)),
        .instr none (.bitXor .b64 "%rdb2" (.reg "%rdb0") (.reg "%rdb1")),
        .instr none (.movUnpack2x32 "%rb0" "%rb1" (.reg "%rdb2")),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb1")),
        .instr none (.shflSyncBfly "%rb2" (.reg "%rb0") (.immU64 16#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb2")),
        .instr none (.shflSyncBfly "%rb2" (.reg "%rb0") (.immU64 8#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb2")),
        .instr none (.shflSyncBfly "%rb2" (.reg "%rb0") (.immU64 4#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb2")),
        .instr none (.shflSyncBfly "%rb2" (.reg "%rb0") (.immU64 2#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb2")),
        .instr none (.shflSyncBfly "%rb2" (.reg "%rb0") (.immU64 1#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb2")),
        .instr (some { predReg := "%p0" }) (.stGlobal .b32 (.regOffset "%rd3" 0) (.reg "%rb0")),
        .instr (some { predReg := "%p1" }) (.stShared .b64 (.regOffset "%rd8" 0) (.reg "%rdb0")),
        .instr none (.barSync 0),
        .instr (some { predReg := "%p1" }) (.ldShared .b64 "%rdb3" (.regOffset "%rd8" 0)),
        .instr (some { predReg := "%p1" }) (.stGlobal .b64 (.regOffset "%rd7" 0) (.reg "%rdb3")),
        .instr none .ret ] }

/-- Multi-CTA (`gridDim.x = numWarps, blockDim.x = 32`) PTX 8.0 work-stealing claim kernel.
    Lane 0 atomically fetches-and-adds `1` to `[head_ptr]`, broadcasts the ticket across all 32
    lanes via 5 butterfly `shfl.sync.bfly.b32` OR-rounds, clamps exhausted tickets
    (`claimed >= queue_len`) to `0xFFFFFFFF`, and lane 0 writes `out_claims_ptr[ctaid.x]`. -/
def bucketClaimKernel : PTXKernel :=
  { name := "warp_bucket_claim"
    params :=
      [ { ty := .u64, name := "head_ptr" },
        { ty := .u32, name := "queue_len" },
        { ty := .u64, name := "out_claims_ptr" } ]
    sharedDecls := []
    regDecls :=
      [ { ty := .pred, prefixName := "%p", count := 2 },
        { ty := .u32, prefixName := "%r", count := 5 },
        { ty := .b32, prefixName := "%rb", count := 2 },
        { ty := .u64, prefixName := "%rd", count := 4 } ]
    body :=
      [ .instr none (.ldParam .u64 "%rd0" "head_ptr"),
        .instr none (.ldParam .u32 "%r2" "queue_len"),
        .instr none (.ldParam .u64 "%rd1" "out_claims_ptr"),
        .instr none (.mov .u32 "%r0" (.sreg .tidX)),
        .instr none (.mov .u32 "%r1" (.sreg .ctaidX)),
        .instr none (.setp .eq .u32 "%p0" (.reg "%r0") (.immU64 0#64)),
        .instr none (.mov .u32 "%r3" (.immU64 0#64)),
        .instr (some { predReg := "%p0" }) (.atomAdd .global .u32 "%r3" (.regOffset "%rd0" 0) (.immU64 1#64)),
        .instr none (.mov .b32 "%rb0" (.reg "%r3")),
        .instr none (.shflSyncBfly "%rb1" (.reg "%rb0") (.immU64 16#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb1")),
        .instr none (.shflSyncBfly "%rb1" (.reg "%rb0") (.immU64 8#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb1")),
        .instr none (.shflSyncBfly "%rb1" (.reg "%rb0") (.immU64 4#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb1")),
        .instr none (.shflSyncBfly "%rb1" (.reg "%rb0") (.immU64 2#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb1")),
        .instr none (.shflSyncBfly "%rb1" (.reg "%rb0") (.immU64 1#64) (.immU64 31#64) (.immU64 0xFFFFFFFF#64)),
        .instr none (.bitOr .b32 "%rb0" (.reg "%rb0") (.reg "%rb1")),
        .instr none (.mov .u32 "%r3" (.reg "%rb0")),
        .instr none (.setp .ge .u32 "%p1" (.reg "%r3") (.reg "%r2")),
        .instr none (.selp .u32 "%r4" (.immU64 0xFFFFFFFF#64) (.reg "%r3") "%p1"),
        .instr none (.mul .wide .u32 "%rd2" (.reg "%r1") (.immU64 4#64)),
        .instr none (.add .none .u64 "%rd3" (.reg "%rd1") (.reg "%rd2")),
        .instr (some { predReg := "%p0" }) (.stGlobal .u32 (.regOffset "%rd3" 0) (.reg "%r4")),
        .instr none .ret ] }

/-- Mutant of `sliceEqCopyKernel` predicating `.barSync 0` on `@%p0` (`tid.x == 0`) and dropping
    `ret` so lanes 1..31 fall off the end without legal `ret` exit, triggering `.barrierDivergence 0`. -/
def divergentBarSliceEqCopyKernel : PTXKernel :=
  { sliceEqCopyKernel with
    name := "warp_slice_eq_copy_divergent_bar"
    body := (sliceEqCopyKernel.body.filter fun s => s != .instr none .ret).map fun
      | .instr none (.barSync 0) => .instr (some { predReg := "%p0" }) (.barSync 0)
      | s => s }

/-- Mutant of `bucketClaimKernel` dropping `@%p0` on `st.global.u32`, causing every lane in a
    CTA to race on `out_claims_ptr[ctaid.x]` (`.dataRace .global 8`). -/
def unpredicatedBucketClaimKernel : PTXKernel :=
  { bucketClaimKernel with
    name := "warp_bucket_claim_unpredicated_store"
    body := bucketClaimKernel.body.map fun
      | .instr (some { predReg := "%p0", negated := false }) (.stGlobal ty addr src) =>
        .instr none (.stGlobal ty addr src)
      | s => s }

/-- PTX 8.0 (`sm_70`) module bundling both warp slice and queue kernels. -/
def warpSliceQueueModule : PTXModule :=
  { versionMajor := 8
    versionMinor := 0
    target := "sm_70"
    addressSize := 64
    kernels := [sliceEqCopyKernel, bucketClaimKernel] }

private def writeU64SliceAux (mem : ByteMemory) (baseAddr : Nat) (words : Array UInt64)
    (idx : Nat) : Nat → Except String ByteMemory
  | 0 => .ok mem
  | k + 1 =>
    match words[idx]? with
    | none => .error s!"writeU64Slice: missing word at index {idx}"
    | some w =>
      match mem.storeBits (baseAddr + idx * 8) 8 (BitVec.ofNat 64 w.toNat) with
      | none => .error s!"writeU64Slice: out-of-bounds store at byte {baseAddr + idx * 8}"
      | some mem' => writeU64SliceAux mem' baseAddr words (idx + 1) k

private def readU64SliceAux (mem : ByteMemory) (baseAddr idx : Nat)
    (acc : Array UInt64) : Nat → Except String (Array UInt64)
  | 0 => .ok acc
  | k + 1 =>
    match mem.loadBits (baseAddr + idx * 8) 8 with
    | none => .error s!"readU64Slice: out-of-bounds load at byte {baseAddr + idx * 8}"
    | some v => readU64SliceAux mem baseAddr (idx + 1) (acc.push (UInt64.ofNat v.toNat)) k

private def readU32SliceAux (mem : ByteMemory) (baseAddr idx : Nat)
    (acc : Array UInt32) : Nat → Except String (Array UInt32)
  | 0 => .ok acc
  | k + 1 =>
    match mem.loadBits (baseAddr + idx * 4) 4 with
    | none => .error s!"readU32Slice: out-of-bounds load at byte {baseAddr + idx * 4}"
    | some v => readU32SliceAux mem baseAddr (idx + 1) (acc.push (UInt32.ofNat v.toNat)) k

/-- Execute `sliceEqCopyKernel` on two 32-word `UInt64` slices via `evalPTXKernel`. -/
def runWarpSliceEqCopyPTX (lhs rhs : Array UInt64) (doCopy : Bool) :
    Except String (Bool × Array UInt64) := do
  if lhs.size != warpSliceWords then
    throw s!"runWarpSliceEqCopyPTX: expected lhs size {warpSliceWords}, got {lhs.size}"
  if rhs.size != warpSliceWords then
    throw s!"runWarpSliceEqCopyPTX: expected rhs size {warpSliceWords}, got {rhs.size}"
  let lhsBase : Nat := 0
  let rhsBase : Nat := warpSliceWords * 8
  let dstBase : Nat := warpSliceWords * 16
  let outEqBase : Nat := warpSliceWords * 24
  let g0 := ByteMemory.zeros (outEqBase + 8)
  let g1 ← writeU64SliceAux g0 lhsBase lhs 0 warpSliceWords
  let g2 ← writeU64SliceAux g1 rhsBase rhs 0 warpSliceWords
  let params : ParamMemory :=
    { params :=
        [ ("lhs_ptr", BitVec.ofNat 64 lhsBase),
          ("rhs_ptr", BitVec.ofNat 64 rhsBase),
          ("dst_ptr", BitVec.ofNat 64 dstBase),
          ("out_eq_ptr", BitVec.ofNat 64 outEqBase),
          ("do_copy", if doCopy then 1#64 else 0#64) ] }
  match evalPTXKernel defaultKernelFuelPerCTA sliceEqCopyKernel
          { x := 1, y := 1, z := 1 } { x := warpSliceWords, y := 1, z := 1 } g2 params with
  | .ok gFinal =>
    match gFinal.loadBits outEqBase 4 with
    | none => .error s!"runWarpSliceEqCopyPTX: out-of-bounds read at out_eq offset {outEqBase}"
    | some eqFlag =>
      let dstWords ← readU64SliceAux gFinal dstBase 0 (Array.mkEmpty warpSliceWords) warpSliceWords
      .ok (eqFlag == 0#64, dstWords)
  | err => .error (formatPTXError err)

/-- Execute `bucketClaimKernel` across `numWarps` CTAs (`blockDim.x = 32`), returning
    `(claimedIndices, finalHead)`. Claims `>= queueLen` are clamped to `0xFFFFFFFF`. -/
def runBucketClaimPTX (initialHead : UInt32) (queueLen numWarps : Nat) :
    Except String (Array UInt32 × UInt32) := do
  if queueLen > UInt32.size - 1 then
    throw s!"runBucketClaimPTX: queueLen {queueLen} exceeds UInt32 range"
  let headBase : Nat := 0
  let outClaimsBase : Nat := 8
  let g0 := ByteMemory.zeros (outClaimsBase + numWarps * 4)
  let g1 ←
    match g0.storeBits headBase 4 (BitVec.ofNat 64 initialHead.toNat) with
    | none => .error "runBucketClaimPTX: failed to initialize head counter"
    | some mem => .ok mem
  let params : ParamMemory :=
    { params :=
        [ ("head_ptr", BitVec.ofNat 64 headBase),
          ("queue_len", BitVec.ofNat 64 queueLen),
          ("out_claims_ptr", BitVec.ofNat 64 outClaimsBase) ] }
  match evalPTXKernel defaultKernelFuelPerCTA bucketClaimKernel
          { x := numWarps, y := 1, z := 1 } { x := warpSliceWords, y := 1, z := 1 } g1 params with
  | .ok gFinal =>
    match gFinal.loadBits headBase 4 with
    | none => .error "runBucketClaimPTX: failed to read final head counter"
    | some headBv =>
      let claims ← readU32SliceAux gFinal outClaimsBase 0 (Array.mkEmpty numWarps) numWarps
      .ok (claims, UInt32.ofNat headBv.toNat)
  | err => .error (formatPTXError err)

/-- Canonical 32-word zero slice used to verify predicated-off copy leaves `dst` untouched. -/
def zeroSlice32 : Array UInt64 := Array.replicate warpSliceWords 0

/-- Representative 32-word 64-bit input slice exercising both 32-bit halves per lane. -/
def sampleSlice : Array UInt64 :=
  (Array.range warpSliceWords).map fun i => 0x0102030405060700 + i.toUInt64

/-- `sampleSlice` with bit 63 flipped on lane 31 to test full-warp high-word mismatch detection. -/
def mutatedSlice : Array UInt64 :=
  sampleSlice.mapIdx fun i w => if i == 31 then w ^^^ 0x8000000000000000 else w

local instance {α : Type} [DecidableEq α] : DecidableEq (Except String α)
  | .ok a, .ok b =>
    if h : a = b then isTrue (congrArg Except.ok h) else isFalse fun e => h (Except.ok.inj e)
  | .error a, .error b =>
    if h : a = b then isTrue (congrArg Except.error h) else isFalse fun e => h (Except.error.inj e)
  | .ok _, .error _ => isFalse fun h => by cases h
  | .error _, .ok _ => isFalse fun h => by cases h

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
/-- Kernel-checked witness: equal slices with `doCopy = true` copy bit-exactly, and a single-bit
    mismatch at lane 31 bit 63 with `doCopy = false` flags inequality and leaves `dst` zeroed. -/
theorem sliceEqCopy_copy_and_mismatch_witness :
    runWarpSliceEqCopyPTX sampleSlice sampleSlice true = .ok (true, sampleSlice) ∧
    runWarpSliceEqCopyPTX sampleSlice mutatedSlice false = .ok (false, zeroSlice32) := by
  decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
/-- Kernel-checked witness: 4 CTAs claiming from head 1 with `queueLen = 3` yield `[1, 2, 0xFFFFFFFF, 0xFFFFFFFF]`
    and final head `5`. -/
theorem bucketClaim_multi_cta_exhaustion_witness :
    runBucketClaimPTX 1 3 4 = .ok (#[1, 2, 0xFFFFFFFF, 0xFFFFFFFF], 5) := by
  decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
/-- Mutant witness: predicating `.barSync 0` on `@%p0` with non-`ret` fallthrough traps with
    `.barrierDivergence 0`. -/
theorem divergentBarSliceEqCopy_barrierDivergence :
    evalPTXKernel defaultKernelFuelPerCTA divergentBarSliceEqCopyKernel
      { x := 1, y := 1, z := 1 } { x := warpSliceWords, y := 1, z := 1 }
      (ByteMemory.zeros (warpSliceWords * 24 + 8))
      { params :=
          [ ("lhs_ptr", 0#64),
            ("rhs_ptr", BitVec.ofNat 64 (warpSliceWords * 8)),
            ("dst_ptr", BitVec.ofNat 64 (warpSliceWords * 16)),
            ("out_eq_ptr", BitVec.ofNat 64 (warpSliceWords * 24)),
            ("do_copy", 0#64) ] } =
      .barrierDivergence 0 := by
  decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
/-- Mutant witness: dropping `@%p0` on `st.global.u32` causes a cross-lane `.dataRace .global 8`. -/
theorem unpredicatedBucketClaim_dataRace :
    evalPTXKernel defaultKernelFuelPerCTA unpredicatedBucketClaimKernel
      { x := 4, y := 1, z := 1 } { x := warpSliceWords, y := 1, z := 1 }
      (ByteMemory.zeros 24)
      { params :=
          [ ("head_ptr", 0#64),
            ("queue_len", 3#64),
            ("out_claims_ptr", 8#64) ] } =
      .dataRace .global 8 := by
  decide +kernel

end LeanNative.CUDA.WarpSliceQueue
