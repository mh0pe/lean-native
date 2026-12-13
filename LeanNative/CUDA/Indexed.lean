import LeanNative.CUDA.MapLower

/-! Output-only indexed kernels and full-warp u32 reductions for the PTX 8.0 backend.
All launches use one-dimensional grids and blocks. The host must allocate aligned,
disjoint storage for all requested elements and initialize the reduction destination.
The scalar index is the low word of a global index that stays wide through the guard. -/
namespace LeanNative.CUDA
open LeanNative.IR LeanNative.IR.LNIR0 LeanNative.Semantics.Wave2Specs

/-- The PTX 8.0 targets tested by this backend. -/
inductive ComputeTarget where
  | sm70 | sm75 | sm80 | sm86 | sm89 | sm90
  deriving Repr, DecidableEq, Inhabited

def ComputeTarget.tag : ComputeTarget → String
  | .sm70 => "sm_70" | .sm75 => "sm_75" | .sm80 => "sm_80"
  | .sm86 => "sm_86" | .sm89 => "sm_89" | .sm90 => "sm_90"

def ComputeTarget.fromCapability : Nat → Option ComputeTarget
  | 70 => some .sm70 | 75 => some .sm75 | 80 => some .sm80
  | 86 => some .sm86 | 89 => some .sm89 | 90 => some .sm90
  | _ => none

/-- A range check for the byte interval [base, base + 4*n). -/
def validWords (base n : Nat) : Bool :=
  base % 4 == 0 && base < 2^64 && base + 4*n ≤ 2^64

/-- Fresh SSA destinations only. Variables 0 and 1 are the index and scalar argument.
A literal must be a well-typed i32 word. Only the low word is observable. -/
def lowerIndexedBody (bound : List VarId) : Code → Option (List PTXStmt × VarId)
  | .ret src => if bound.contains src then some ([], src) else none
  | .letLit d (.scalar .i32) (.word .i32 bits) k => do
      guard (!bound.contains d)
      let (tail, src) ← lowerIndexedBody (d :: bound) k
      let mov := PTXInstr.mov .u32 (laneReg d) (.immU64 (bits &&& 0xffffffff#64))
      return (.instr (some mapLaneGuard) mov :: tail, src)
  | .letOp d (.scalar .i32) op args k => do
      guard (!bound.contains d && args.all bound.contains)
      let instr ← lowerLaneOp .i32 d op args
      let (tail, src) ← lowerIndexedBody (d :: bound) k
      return (.instr (some mapLaneGuard) instr :: tail, src)
  | _ => none

private def alwaysI (i : PTXInstr) := PTXStmt.instr none i
private def activeI (i : PTXInstr) := PTXStmt.instr (some mapLaneGuard) i
private def atP1 (i : PTXInstr) := PTXStmt.instr (some ⟨"%p1", false⟩) i
private def imm (i : Nat) := PTXOperand.immU64 (BitVec.ofNat 64 i)

private def commonRegs : List PTXRegDecl :=
  [⟨.u64, "%rd", 13⟩, ⟨.u32, "%idx", 3⟩, ⟨.pred, "%p", 2⟩]

/-- Bind out_ptr, seed, count exactly as native_hello does. No dummy input buffer.
Use mul.wide on the bounded index for the byte offset, including offsets over 4 GiB. -/
def lowerIndexedKernel (name : String) (body : Code) : Option PTXKernel := do
  let (steps, src) ← lowerIndexedBody [0,1] body
  return {
    name
    params := [⟨.u64, mapOutParam⟩, ⟨.u32, "seed"⟩, ⟨.u32, mapCountParam⟩]
    regDecls := commonRegs ++ [⟨.u32, "%r", max 2 (body.maxVar + 1)⟩]
    body := [
      alwaysI (.ldParam .u64 "%rd1" mapOutParam),
      alwaysI (.ldParam .u32 "%r1" "seed"),
      alwaysI (.ldParam .u32 "%r0" mapCountParam),
      alwaysI (.cvt .none .u64 .u32 "%rd2" (.reg "%r0"))
    ] ++ mapIndexGuard ++ [
      activeI (.cvt .none .u32 .u64 "%r0" (.reg "%rd7")),
      activeI (.mul .wide .u32 "%rd9" (.reg "%r0") (imm 4))
    ] ++ steps ++ mapStoreOut .u32 src ++ [alwaysI .ret] }

/-- Independent input to the lowering, matching the nvdriver GV100 reference. -/
def nvHelloBody : Code :=
  .letLit 2 (.scalar .i32) (.word .i32 0x9e3779b9#64) <|
  .letOp 3 (.scalar .i32) (.mul .i32) [0,2] <|
  .letOp 4 (.scalar .i32) (.bxor .i32) [1,3] <| .ret 4

def indexedModule (target : ComputeTarget) (name : String) (body : Code) : Option PTXModule :=
  (lowerIndexedKernel name body).map fun k => { target := target.tag, kernels := [k] }

def warpDistances : List Nat := [1,2,4,8,16]

/-- Butterfly with a full mask. Inactive data lanes supply zero and still participate. -/
def warpSteps : List PTXStmt :=
  warpDistances.flatMap fun distance => [
    alwaysI (.shflSyncBfly "%r2" (.reg "%r1") (imm distance) (imm 31) (imm 0xffffffff)),
    alwaysI (.add .none .u32 "%r1" (.reg "%r1") (.reg "%r2")) ]

/-- One lane per warp publishes its sum. The whole block reaches the barrier
before the first warp reads the scratch array. Only that warp proceeds. -/
def mergeWarps (warps : Nat) : List PTXStmt := [
  alwaysI (.bitAnd .b32 "%r3" (.reg "%idx0") (imm 31)),
  alwaysI (.setp .eq .u32 "%p1" (.reg "%r3") (imm 0)),
  alwaysI (.shr .u32 "%r4" (.reg "%idx0") (imm 5)),
  alwaysI (.mov .u64 "%rd3" (.sym "partials")),
  atP1 (.mad .wide .u32 "%rd4" (.reg "%r4") (imm 4) (.reg "%rd3")),
  atP1 (.stShared .u32 (.regOffset "%rd4" 0) (.reg "%r1")),
  alwaysI (.barSync 0),
  alwaysI (.setp .ge .u32 "%p1" (.reg "%idx0") (imm 32)),
  atP1 .ret,
  alwaysI (.mov .u32 "%r1" (imm 0)),
  alwaysI (.setp .lt .u32 "%p1" (.reg "%idx0") (imm warps)),
  atP1 (.mad .wide .u32 "%rd4" (.reg "%idx0") (imm 4) (.reg "%rd3")),
  atP1 (.ldShared .u32 "%r1" (.regOffset "%rd4" 0))
  ] ++ warpSteps

/-- Select a register-only reduction for one warp, otherwise a second
warp reduction with at most 128 bytes of shared scratch. Exactly one
global atomic addition per block, accumulating modulo 2^32. -/
def lowerSum (target : ComputeTarget) (threads : Nat) : Option PTXModule := do
  guard (32 ≤ threads && threads ≤ 1024 && threads % 32 == 0)
  let warps := threads / 32
  let k : PTXKernel := {
    name := s!"sum_u32_{threads}"
    params := [⟨.u64, mapInParam⟩, ⟨.u64, mapOutParam⟩, ⟨.u64, mapCountParam⟩]
    sharedDecls := if warps == 1 then [] else [⟨4, .u32, "partials", warps⟩]
    regDecls := commonRegs ++ [⟨.u32, "%r", 5⟩]
    body := mapPrologue ++ [
      alwaysI (.setp .ne .u32 "%p1" (.reg "%idx2") (imm threads)),
      atP1 .ret,
      alwaysI (.mov .u32 "%r1" (imm 0))
    ] ++ mapLoadIn .u32 1 ++ warpSteps ++
    (if warps == 1 then [] else mergeWarps warps) ++ [
      alwaysI (.setp .eq .u32 "%p1" (.reg "%idx0") (imm 0)),
      atP1 (.cvtaToGlobal .u64 "%rd11" (.reg "%rd1")),
      atP1 (.atomAdd .global .u32 "%r0" (.regOffset "%rd11" 0) (.reg "%r1")),
      alwaysI .ret ] }
  return { target := target.tag, kernels := [k] }

/-- An explicit 1D launch contract for the low-word index variant. Even the
last padded lane must fit, so n alone is insufficient to select this path. -/
def fitsIndex32 (blocks threads : Nat) : Bool :=
  0 < blocks && blocks ≤ 2147483647 && 0 < threads && threads ≤ 1024 &&
    blocks * threads ≤ 2^32

/-- The exit dominates the straight-line pure lane body. -/
def insideRange : List PTXStmt → Option (List PTXStmt)
  | [] => some []
  | .instr (some g) i :: tail => do
    guard (g == mapLaneGuard)
    return alwaysI i :: (← insideRange tail)
  | _ => none

/-- Specialize the index when the caller supplies the complete padded launch.
Keep the wide path available for dynamic launches. Do not reuse the narrow
kernel outside the checked launch. The address multiply-add is always wide. -/
def planIndexed (target : ComputeTarget) (name : String) (body : Code)
    (blocks threads : Nat) : Option PTXModule := do
  guard (0 < blocks && blocks ≤ 2147483647 && 0 < threads && threads ≤ 1024)
  if !fitsIndex32 blocks threads then indexedModule target name body else
    let (steps, src) ← lowerIndexedBody [0,1] body
    let code ← insideRange steps
    let k : PTXKernel := {
      name
      params := [⟨.u64, mapOutParam⟩, ⟨.u32, "seed"⟩, ⟨.u32, mapCountParam⟩]
      regDecls := [⟨.u64,"%rd",3⟩, ⟨.u32,"%idx",4⟩, ⟨.pred,"%p",1⟩,
        ⟨.u32,"%r",max 2 (body.maxVar + 1)⟩]
      body := [
        alwaysI (.mov .u32 "%idx1" (.sreg .ctaidX)),
        alwaysI (.mov .u32 "%idx2" (.sreg .ntidX)),
        alwaysI (.mov .u32 "%idx0" (.sreg .tidX)),
        alwaysI (.ldParam .u32 "%idx3" mapCountParam),
        alwaysI (.mad .lo .u32 "%r0" (.reg "%idx1") (.reg "%idx2") (.reg "%idx0")),
        alwaysI (.setp .ge .u32 "%p0" (.reg "%r0") (.reg "%idx3")),
        activeI .ret,
        alwaysI (.ldParam .u64 "%rd0" mapOutParam),
        alwaysI (.ldParam .u32 "%r1" "seed"),
        alwaysI (.cvtaToGlobal .u64 "%rd1" (.reg "%rd0")),
        alwaysI (.mad .wide .u32 "%rd2" (.reg "%r0") (imm 4) (.reg "%rd1"))
      ] ++ code ++ [
        alwaysI (.stGlobal .u32 (.regOffset "%rd2" 0) (.reg (laneReg src))),
        alwaysI .ret ] }
    return { target := target.tag, kernels := [k] }

/-- Apply the same launch specialization to an existing i32 or i64 map.
Retain its u64 count and perform separate wide byte-address calculations.
A grid which might wrap uses the general lowering unchanged. -/
def planMap (target : ComputeTarget) (name : String) (s : MapShape)
    (blocks threads : Nat) : Option PTXModule := do
  guard (0 < blocks && blocks ≤ 2147483647 && 0 < threads && threads ≤ 1024)
  let k ← lowerMapKernel name s
  if !fitsIndex32 blocks threads then
    return { target := target.tag, kernels := [k] }
  let (steps, src) ← lowerLaneBody s.elem s.body
  let code ← insideRange steps
  let p ← s.params.head?
  let ty := mapPTXType s.elem
  let stride := imm (if s.elem == .i64 then 8 else 4)
  let body := [
    alwaysI (.mov .u32 "%idx1" (.sreg .ctaidX)),
    alwaysI (.mov .u32 "%idx2" (.sreg .ntidX)),
    alwaysI (.mov .u32 "%idx0" (.sreg .tidX)),
    alwaysI (.ldParam .u64 "%rd2" mapCountParam),
    alwaysI (.mad .lo .u32 "%idx0" (.reg "%idx1") (.reg "%idx2") (.reg "%idx0")),
    alwaysI (.cvt .none .u64 .u32 "%rd7" (.reg "%idx0")),
    alwaysI (.setp .ge .u64 "%p0" (.reg "%rd7") (.reg "%rd2")),
    activeI .ret,
    alwaysI (.ldParam .u64 "%rd0" mapInParam),
    alwaysI (.ldParam .u64 "%rd1" mapOutParam),
    alwaysI (.cvtaToGlobal .u64 "%rd8" (.reg "%rd0")),
    alwaysI (.mad .wide .u32 "%rd10" (.reg "%idx0") stride (.reg "%rd8")),
    alwaysI (.ldGlobal ty (laneReg p.id) (.regOffset "%rd10" 0))
  ] ++ code ++ [
    alwaysI (.cvtaToGlobal .u64 "%rd11" (.reg "%rd1")),
    alwaysI (.mad .wide .u32 "%rd12" (.reg "%idx0") stride (.reg "%rd11")),
    alwaysI (.stGlobal ty (.regOffset "%rd12" 0) (.reg (laneReg src))),
    alwaysI .ret ]
  return { target := target.tag, kernels := [{ k with body }] }

def indexedFixtures : List (String × Option PTXModule) :=
  [("map_double_bounded", planMap .sm70 "map_double" mapDoubleShape 32769 256),
   ("map_allops_i64_bounded", planMap .sm70 "map_allops_i64" (mapAllOpsShape .i64) 2 64),
   ("native_hello", indexedModule .sm70 "native_hello" nvHelloBody),
   ("native_hello_bounded", planIndexed .sm70 "native_hello" nvHelloBody 32769 256)] ++
  [32, 96, 256, 1024].map fun t => (s!"sum_u32_{t}", lowerSum .sm70 t)

end LeanNative.CUDA
