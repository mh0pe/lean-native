namespace LeanNative.MetaGPU

@[inline] def mixHash64 (a b : UInt64) : UInt64 :=
  (a ^^^ (b + 0x9E3779B97F4A7C15)) * 0xBF58476D1CE4E5B9

/-- 32-bit Arena expression reference: bit 31 = 0 -> PersistentEnv (`m_rc == 0`),
    bit 31 = 1 -> local BumpArena; `0xFFFFFFFF` = `none`. -/
structure ArenaRef where
  raw : UInt32
  deriving Repr, DecidableEq, Inhabited, BEq, Hashable

namespace ArenaRef
def none : ArenaRef := ⟨0xFFFFFFFF⟩
@[inline] def isNone (r : ArenaRef) : Bool := r.raw == 0xFFFFFFFF
@[inline] def isSome (r : ArenaRef) : Bool := r.raw != 0xFFFFFFFF
@[inline] def mkPersistent (idx : Nat) : ArenaRef := ⟨idx.toUInt32 &&& 0x7FFFFFFF⟩
@[inline] def mkLocal (idx : Nat) : ArenaRef := ⟨(idx.toUInt32 &&& 0x7FFFFFFF) ||| 0x80000000⟩
@[inline] def isPersistent (r : ArenaRef) : Bool := r.raw != 0xFFFFFFFF && (r.raw &&& 0x80000000) == 0
@[inline] def isLocal (r : ArenaRef) : Bool := r.raw != 0xFFFFFFFF && (r.raw &&& 0x80000000) != 0
@[inline] def index (r : ArenaRef) : Nat := (r.raw &&& 0x7FFFFFFF).toNat
end ArenaRef

/-- 30-bit Universe Level reference (`0..0x3FFFFFFF`): bit 29 = `isLocal`, `0x3FFFFFFF` = `none`,
    so two `LevelRef`s pack losslessly into one 64-bit `PackedLevel` word (`4 + 30 + 30 = 64`). -/
structure LevelRef where
  raw : UInt32
  deriving Repr, DecidableEq, Inhabited, BEq, Hashable

namespace LevelRef
def none : LevelRef := ⟨0x3FFFFFFF⟩
@[inline] def isNone (r : LevelRef) : Bool := (r.raw &&& 0x3FFFFFFF) == 0x3FFFFFFF
@[inline] def isSome (r : LevelRef) : Bool := (r.raw &&& 0x3FFFFFFF) != 0x3FFFFFFF
@[inline] def mkPersistent (idx : Nat) : LevelRef := ⟨idx.toUInt32 &&& 0x1FFFFFFF⟩
@[inline] def mkLocal (idx : Nat) : LevelRef := ⟨(idx.toUInt32 &&& 0x1FFFFFFF) ||| 0x20000000⟩
@[inline] def isPersistent (r : LevelRef) : Bool := !r.isNone && (r.raw &&& 0x20000000) == 0
@[inline] def isLocal (r : LevelRef) : Bool := !r.isNone && (r.raw &&& 0x20000000) != 0
@[inline] def index (r : LevelRef) : Nat := (r.raw &&& 0x1FFFFFFF).toNat
end LevelRef

inductive LevelTag where
  | zero | succ | max | imax | param | mvar
  deriving Repr, DecidableEq, Inhabited, BEq

namespace LevelTag
def toUInt64 : LevelTag → UInt64
  | .zero => 0 | .succ => 1 | .max => 2 | .imax => 3 | .param => 4 | .mvar => 5
def ofUInt64? : UInt64 → Option LevelTag
  | 0 => some .zero | 1 => some .succ | 2 => some .max
  | 3 => some .imax | 4 => some .param | 5 => some .mvar | _ => Option.none
end LevelTag

structure PackedLevel where
  word : UInt64
  deriving Repr, DecidableEq, Inhabited, BEq, Hashable

namespace PackedLevel
def pack (tag : LevelTag) (a b : UInt32 := 0) : PackedLevel :=
  ⟨(tag.toUInt64 <<< 60) |||
   (((a &&& 0x3FFFFFFF).toUInt64) <<< 30) |||
   ((b &&& 0x3FFFFFFF).toUInt64)⟩
def tag? (pl : PackedLevel) : Option LevelTag := LevelTag.ofUInt64? (pl.word >>> 60)
def rawA (pl : PackedLevel) : UInt32 := ((pl.word >>> 30) &&& 0x3FFFFFFF).toUInt32
def rawB (pl : PackedLevel) : UInt32 := (pl.word &&& 0x3FFFFFFF).toUInt32
def refA (pl : PackedLevel) : LevelRef := ⟨pl.rawA⟩
def refB (pl : PackedLevel) : LevelRef := ⟨pl.rawB⟩
end PackedLevel

inductive ExprTag where
  | bvar | fvar | mvar | sort | const | app | lam | forallE | letE | lit | mdata | proj
  deriving Repr, DecidableEq, Inhabited, BEq

namespace ExprTag
def toUInt64 : ExprTag → UInt64
  | .bvar => 0 | .fvar => 1 | .mvar => 2 | .sort => 3 | .const => 4 | .app => 5
  | .lam => 6 | .forallE => 7 | .letE => 8 | .lit => 9 | .mdata => 10 | .proj => 11
def ofUInt64? : UInt64 → Option ExprTag
  | 0 => some .bvar | 1 => some .fvar | 2 => some .mvar | 3 => some .sort
  | 4 => some .const | 5 => some .app | 6 => some .lam | 7 => some .forallE
  | 8 => some .letE | 9 => some .lit | 10 => some .mdata | 11 => some .proj
  | _ => Option.none
end ExprTag

inductive BinderKind where
  | default | implicit | strictImplicit | instImplicit
  deriving Repr, DecidableEq, Inhabited, BEq

namespace BinderKind
def toUInt8 : BinderKind → UInt8
  | .default => 0 | .implicit => 1 | .strictImplicit => 2 | .instImplicit => 3
def ofUInt8 : UInt8 → BinderKind
  | 1 => .implicit | 2 => .strictImplicit | 3 => .instImplicit | _ => .default
end BinderKind

/-- 128-bit (`lo`, `hi`) packed representation covering all 12 `Lean.Expr` constructors:
    - `bvar`: `a = deBruijnIdx`
    - `fvar`: `a = fvarId`
    - `mvar`: `a = mvarId`
    - `sort`: `a = levelRef.raw`
    - `const`: `a = nameId`, `b = extraOff` (bit 31 of `b` = 1 if in local `MetaArena.extra`, 0 if in `PersistentEnv.extraWords`), `c = numLevels`
    - `app`: `a = fnRef.raw`, `b = argRef.raw`
    - `lam` / `forallE`: `a = binderNameId`, `b = domainRef.raw`, `c = bodyRef.raw`, `subKind = BinderKind.toUInt8`
    - `letE`: `a = binderNameId`, `b = typeRef.raw`, `c = extraPairOff` (bit 31 = isLocalExtra; `extra[off] = valRef.raw`, `extra[off+1] = bodyRef.raw`), `subKind = if nonDep then 1 else 0`
    - `lit`: `subKind = 0` -> inline 64-bit `Nat` (`a = lo32, b = hi32`); `subKind = 1` -> `String` (`a = stringInternId`); `subKind = 2` -> big `Nat` decimal string (`a = stringInternId`)
    - `mdata`: `a = innerRef.raw`
    - `proj`: `a = structNameId`, `b = fieldIdx`, `c = structExprRef.raw` -/
structure PackedExpr where
  lo : UInt64
  hi : UInt64
  deriving Repr, DecidableEq, Inhabited, BEq, Hashable

namespace PackedExpr
def flagLooseBVar : UInt8 := 1
def flagHasMVar   : UInt8 := 2
def flagHasFVar   : UInt8 := 4

def pack (tag : ExprTag) (subKind : UInt8 := 0) (flags : UInt8 := 0)
    (hash16 : UInt16 := 0) (a b c : UInt32 := 0) : PackedExpr :=
  let lo : UInt64 :=
    (tag.toUInt64 <<< 60) |||
    (((subKind &&& 0xF).toUInt64) <<< 56) |||
    ((flags.toUInt64) <<< 48) |||
    ((hash16.toUInt64) <<< 32) |||
    a.toUInt64
  let hi : UInt64 := (b.toUInt64 <<< 32) ||| c.toUInt64
  { lo, hi }

def tag? (e : PackedExpr) : Option ExprTag := ExprTag.ofUInt64? (e.lo >>> 60)
def subKind (e : PackedExpr) : UInt8 := ((e.lo >>> 56) &&& 0xF).toUInt8
def flags (e : PackedExpr) : UInt8 := ((e.lo >>> 48) &&& 0xFF).toUInt8
def hash16 (e : PackedExpr) : UInt16 := ((e.lo >>> 32) &&& 0xFFFF).toUInt16
def a (e : PackedExpr) : UInt32 := (e.lo &&& 0xFFFFFFFF).toUInt32
def b (e : PackedExpr) : UInt32 := (e.hi >>> 32).toUInt32
def c (e : PackedExpr) : UInt32 := (e.hi &&& 0xFFFFFFFF).toUInt32
def refA (e : PackedExpr) : ArenaRef := ⟨e.a⟩
def refB (e : PackedExpr) : ArenaRef := ⟨e.b⟩
def refC (e : PackedExpr) : ArenaRef := ⟨e.c⟩
def levelA (e : PackedExpr) : LevelRef := ⟨e.a⟩
def hasLooseBVar (e : PackedExpr) : Bool := (e.flags &&& flagLooseBVar) != 0
def hasMVar (e : PackedExpr) : Bool := (e.flags &&& flagHasMVar) != 0
def hasFVar (e : PackedExpr) : Bool := (e.flags &&& flagHasFVar) != 0
end PackedExpr

inductive ReducibilityHint where
  | opaqueHint | abbrevHint | regular (height : UInt32)
  deriving Repr, DecidableEq, Inhabited, BEq

inductive TransparencyMode where
  | reducible | instances | default | all
  deriving Repr, DecidableEq, Inhabited, BEq

namespace TransparencyMode
def toUInt8 : TransparencyMode → UInt8
  | .reducible => 1 | .instances => 2 | .default => 3 | .all => 4
end TransparencyMode

inductive ConstKind where
  | axiomInfo | defnInfo | thmInfo | opaqueInfo | quotInfo | inductInfo | ctorInfo | recInfo
  deriving Repr, DecidableEq, Inhabited, BEq

structure RecRuleEntry where
  ctorNameId : UInt32
  nfields    : UInt32
  rhsRef     : ArenaRef
  deriving Repr, DecidableEq, Inhabited, BEq

structure PackedConstInfo where
  nameId             : UInt32
  kind               : ConstKind
  numLevelParams     : UInt16 := 0
  levelParamNamesOff : UInt32 := 0
  typeRef            : ArenaRef := ArenaRef.none
  valueRef           : ArenaRef := ArenaRef.none
  reducibility       : ReducibilityHint := .opaqueHint
  numParams          : UInt16 := 0
  numMotives         : UInt16 := 0
  numMinors          : UInt16 := 0
  numIndices         : UInt16 := 0
  ctorIndex          : UInt16 := 0
  numFields          : UInt16 := 0
  recRulesOff        : UInt32 := 0
  recRulesLen        : UInt16 := 0
  isUnsafe           : Bool := false
  deriving Repr, DecidableEq, Inhabited, BEq

structure DiscrSig64 where
  sig              : UInt64
  mask             : UInt64
  declId           : UInt32
  proofConstNameId : UInt32 := 0
  lhsRef           : ArenaRef := ArenaRef.none
  rhsRef           : ArenaRef := ArenaRef.none
  numMVars         : UInt16 := 0
  isSymm           : Bool := false
  deriving Repr, DecidableEq, Inhabited, BEq

namespace DiscrSig64
def deadSentinel : DiscrSig64 :=
  { sig := 0xFFFFFFFFFFFFFFFF, mask := 0xFFFFFFFFFFFFFFFF, declId := 0xFFFFFFFF }
end DiscrSig64

structure DiscrEntrySpec where
  declId           : UInt32
  proofConstNameId : UInt32 := 0
  lhsRef           : ArenaRef
  rhsRef           : ArenaRef
  numMVars         : UInt16 := 0
  isSymm           : Bool := false
  deriving Repr, DecidableEq, Inhabited, BEq

structure Tile32 where
  entries : Array DiscrSig64
  deriving Repr, DecidableEq, Inhabited, BEq

structure WarpProbeOut where
  ballot    : UInt32
  firstLane : UInt32
  deriving Repr, DecidableEq, Inhabited, BEq

structure SavedCursor where
  exprTop  : Nat := 0
  levelTop : Nat := 0
  extraTop : Nat := 0
  mvarTop  : Nat := 0
  lmvarTop : Nat := 0
  trailTop : Nat := 0
  lctxTop  : Nat := 0
  deriving Repr, DecidableEq, Inhabited, BEq

structure GoalEntry where
  mvarId : UInt32
  target : ArenaRef
  deriving Repr, DecidableEq, Inhabited, BEq

inductive RpcKind where
  | propSatCnf
  | uint64DecideEq
  | natArithCert
  | forbiddenHostIO (sym : String)
  deriving Repr, DecidableEq, Inhabited, BEq

inductive MetaTrapOp where
  | metaWhnf
  | metaInferType
  | metaIsDefEq
  | metaSynthInstance (strict : Bool)
  | metaMVarGetType
  | metaMVarAssign
  | metaMVarIsAssigned
  | metaSaveState
  | metaRestoreState
  | metaMkFreshMVar
  | exprApp
  | exprConst
  | exprMVarId
  deriving Repr, DecidableEq, Inhabited, BEq

namespace MetaTrapOp
def toUInt8 : MetaTrapOp → UInt8
  | .metaWhnf => 0
  | .metaInferType => 1
  | .metaIsDefEq => 2
  | .metaSynthInstance false => 3
  | .metaSynthInstance true => 4
  | .metaMVarGetType => 5
  | .metaMVarAssign => 6
  | .metaMVarIsAssigned => 7
  | .metaSaveState => 8
  | .metaRestoreState => 9
  | .metaMkFreshMVar => 10
  | .exprApp => 11
  | .exprConst => 12
  | .exprMVarId => 13
def ofUInt8? : UInt8 → Option MetaTrapOp
  | 0 => some .metaWhnf
  | 1 => some .metaInferType
  | 2 => some .metaIsDefEq
  | 3 => some (.metaSynthInstance false)
  | 4 => some (.metaSynthInstance true)
  | 5 => some .metaMVarGetType
  | 6 => some .metaMVarAssign
  | 7 => some .metaMVarIsAssigned
  | 8 => some .metaSaveState
  | 9 => some .metaRestoreState
  | 10 => some .metaMkFreshMVar
  | 11 => some .exprApp
  | 12 => some .exprConst
  | 13 => some .exprMVarId
  | _ => Option.none
end MetaTrapOp

inductive VmYieldKind where
  | running
  | whnf
  | isDefEq
  | discrMatch32
  | hostRpc
  | metaTrap (op : MetaTrapOp)
  | haltOk
  | haltErr (msg : String)
  deriving Repr, DecidableEq, Inhabited, BEq

structure PackedFlatOp where
  lo : UInt64 := 0
  hi : UInt64 := 0
  deriving Repr, DecidableEq, Inhabited, BEq, Hashable

namespace PackedFlatOp
def pack (opcode subOp : UInt8) (dst a0 a1 : UInt16) (w0 w1 : UInt32) : PackedFlatOp :=
  let lo : UInt64 :=
    opcode.toUInt64 |||
    (subOp.toUInt64 <<< 8) |||
    (dst.toUInt64 <<< 16) |||
    (a0.toUInt64 <<< 32) |||
    (a1.toUInt64 <<< 48)
  let hi : UInt64 := w0.toUInt64 ||| (w1.toUInt64 <<< 32)
  { lo, hi }
def opcode (p : PackedFlatOp) : UInt8 := (p.lo &&& 0xFF).toUInt8
def subOp (p : PackedFlatOp) : UInt8 := ((p.lo >>> 8) &&& 0xFF).toUInt8
def dst (p : PackedFlatOp) : UInt16 := ((p.lo >>> 16) &&& 0xFFFF).toUInt16
def a0 (p : PackedFlatOp) : UInt16 := ((p.lo >>> 32) &&& 0xFFFF).toUInt16
def a1 (p : PackedFlatOp) : UInt16 := ((p.lo >>> 48) &&& 0xFFFF).toUInt16
def w0 (p : PackedFlatOp) : UInt32 := (p.hi &&& 0xFFFFFFFF).toUInt32
def w1 (p : PackedFlatOp) : UInt32 := (p.hi >>> 32).toUInt32
end PackedFlatOp

inductive GpuBackendKind where
  | leanArena
  | portableCppTileEngine
  | cudaHardware (deviceName : String) (major : UInt32) (minor : UInt32)
  | vulkanSubgroup (deviceName : String)
  | llvmFreestanding (targetTriple : String)
  deriving Repr, DecidableEq, Inhabited, BEq

namespace MgpuABI
def magic : UInt64 := 0x4D47505530303032
def version : UInt32 := 2
def headerBytes : Nat := 128
def sectionCount : Nat := 12
def sectionDirOffset : Nat := 128
def sectionEntryBytes : Nat := 16
def payloadStartOffset : Nat := 320

-- Header flags
def flagPtxVerify : UInt32 := 1
def flagAllDone : UInt32 := 2
def flagHasPendingRpc : UInt32 := 4
def flagFatalError : UInt32 := 8

-- Header byte offsets
def offMagic : Nat := 0
def offVersion : Nat := 8
def offFlags : Nat := 12
def offNumJobs : Nat := 16
def offNumWarps : Nat := 20
def offStepBudget : Nat := 24
def offMetaFuel : Nat := 28
def offTotalBytes : Nat := 32
def offSectionCount : Nat := 36
def offCompletedOk : Nat := 40
def offWhnfBatches : Nat := 44
def offDefEqBatches : Nat := 48
def offDiscr32Batches : Nat := 52
def offPtxProbeLaunches : Nat := 56
def offPtxQueueClaims : Nat := 60
def offHostRpcFlushes : Nat := 64
def offStolenTasks : Nat := 68
def offSynthBatches : Nat := 72
def offMetaTrapBatches : Nat := 76
def offNextJobIdx : Nat := 80
def offPendingRpcCount : Nat := 84

-- Section indices (0..11)
def secLevels : Nat := 0
def secExprs : Nat := 1
def secExtra : Nat := 2
def secConsts : Nat := 3
def secRecRules : Nat := 4
def secDiscrTiles : Nat := 5
def secClassInsts : Nat := 6
def secBytecodeFns : Nat := 7
def secBytecodeOps : Nat := 8
def secBytecodeAux : Nat := 9
def secJobSlabs : Nat := 10
def secRpcRing : Nat := 11

-- Section strides
def levelStride : Nat := 8
def exprStride : Nat := 16
def extraStride : Nat := 4
def constStride : Nat := 64
def recRuleStride : Nat := 16
def discrTileEntryBytes : Nat := 48
def discrTileStride : Nat := 48 * 32
def classInstStride : Nat := 32
def bytecodeFnStride : Nat := 16
def bytecodeOpStride : Nat := 16
def bytecodeAuxStride : Nat := 4
/-- Special name IDs stored in `aux[0..15]` (`0xFFFFFFFF` if absent):
    `[0]=Eq, [1]=Eq.refl, [2]=Eq.mp, [3]=And, [4]=Nat, [5]=Nat.zero, [6]=Nat.succ,
     [7]=Nat.add, [8]=Nat.sub, [9]=Nat.mul, [10]=Nat.beq, [11]=Nat.ble,
     [12]=Bool.true, [13]=Bool.false, [14]=Prop_unused, [15]=reserved`. -/
def specialNamesCount : Nat := 16
def rpcRingSlotBytes : Nat := 256

-- PackedFlatOp opcodes (0..17)
def opLetLit : UInt8 := 0
def opPrimOp : UInt8 := 1
def opAllocObj : UInt8 := 2
def opReuseObj : UInt8 := 3
def opRcNoop : UInt8 := 4
def opCallFn : UInt8 := 5
def opApplyDyn : UInt8 := 6
def opBranchCases : UInt8 := 7
def opMoveParallel : UInt8 := 8
def opGuardBranch : UInt8 := 9
def opTrapWhnf : UInt8 := 10
def opTrapIsDefEq : UInt8 := 11
def opTrapDiscr32 : UInt8 := 12
def opTrapHostRpc : UInt8 := 13
def opTrapMetaM : UInt8 := 14
def opReadRpcWord : UInt8 := 15
def opRet : UInt8 := 16
def opUnreachable : UInt8 := 17

-- VmVal binary tags (0..5)
def valWord : UInt8 := 0
def valImm : UInt8 := 1
def valHeapRef : UInt8 := 2
def valClosure : UInt8 := 3
def valArenaExpr : UInt8 := 4
def valUnit : UInt8 := 5

-- Fixed per-job capacities and layout (16-byte aligned total `jobSlabBytes`)
def jobHeaderBytes : Nat := 128
def exprCap : Nat := 1024
def levelCap : Nat := 256
def extraCap : Nat := 1024
def mvarCap : Nat := 128
def mvarSlotBytes : Nat := 32
def lmvarCap : Nat := 64
def trailCap : Nat := 512
def lctxCap : Nat := 128
def lctxEntryBytes : Nat := 16
def regCap : Nat := 256
def regBytes : Nat := 16
def frameCap : Nat := 32
def frameBytes : Nat := 16
def heapCap : Nat := 256
/-- Per heap object: `u32 tag, u32 len, u64 pad, 8 * 16-byte fields`. -/
def heapObjBytes : Nat := 144
def rpcWitnessCap : Nat := 16

def jobOffExprLo : Nat := jobHeaderBytes
def jobOffExprHi : Nat := jobOffExprLo + exprCap * 8
def jobOffLevels : Nat := jobOffExprHi + exprCap * 8
def jobOffExtra : Nat := jobOffLevels + levelCap * 8
def jobOffMVars : Nat := jobOffExtra + extraCap * 4
def jobOffLMVars : Nat := jobOffMVars + mvarCap * mvarSlotBytes
def jobOffTrail : Nat := jobOffLMVars + lmvarCap * 4
def jobOffLCtx : Nat := jobOffTrail + trailCap * 8
def jobOffRegs : Nat := jobOffLCtx + lctxCap * lctxEntryBytes
def jobOffFrames : Nat := jobOffRegs + regCap * regBytes
def jobOffHeap : Nat := jobOffFrames + frameCap * frameBytes
def jobOffRpcWitness : Nat := jobOffHeap + heapCap * heapObjBytes
def jobSlabRawBytes : Nat := jobOffRpcWitness + rpcWitnessCap * 8
def jobSlabBytes : Nat := ((jobSlabRawBytes + 15) / 16) * 16
end MgpuABI

end LeanNative.MetaGPU
