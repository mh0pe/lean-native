import Lean
import Lean.Compiler.LCNF.Basic
import LeanNative.IR.LNIR0
import LeanNative.CUDA.Syntax
import LeanNative.CUDA.Eval
import LeanNative.MetaGPU.Types

namespace LeanNative.MetaGPU

structure PersistentEnv where
  names       : Array Lean.Name := #[]
  nameToId    : Std.HashMap Lean.Name UInt32 := {}
  strings     : Array String := #[]
  stringToId  : Std.HashMap String UInt32 := {}
  levels      : Array PackedLevel := #[]
  exprs       : Array PackedExpr := #[]
  extraWords  : Array UInt32 := #[]
  consts      : Array PackedConstInfo := #[]
  constByName : Std.HashMap UInt32 UInt32 := {}
  recRules    : Array RecRuleEntry := #[]
  deriving Inhabited

namespace PersistentEnv
@[inline] def getExpr? (p : PersistentEnv) (idx : Nat) : Option PackedExpr := p.exprs[idx]?
@[inline] def getLevel? (p : PersistentEnv) (idx : Nat) : Option PackedLevel := p.levels[idx]?
@[inline] def getExtra? (p : PersistentEnv) (idx : Nat) : Option UInt32 := p.extraWords[idx]?
@[inline] def findConstByNameId? (p : PersistentEnv) (nameId : UInt32) : Option PackedConstInfo :=
  match p.constByName[nameId]? with
  | some cid => p.consts[cid.toNat]?
  | Option.none => Option.none
end PersistentEnv

structure MVarSlot where
  typeRef    : ArenaRef := ArenaRef.none
  lctxStart  : UInt32 := 0
  lctxLen    : UInt32 := 0
  assignment : ArenaRef := ArenaRef.none
  depth      : UInt16 := 0
  deriving Repr, DecidableEq, Inhabited, BEq

structure LocalDeclEntry where
  fvarId  : UInt32
  nameId  : UInt32
  typeRef : ArenaRef
  valRef  : ArenaRef := ArenaRef.none
  deriving Repr, DecidableEq, Inhabited, BEq

structure MetaArena where
  exprLo   : Array UInt64 := #[]
  exprHi   : Array UInt64 := #[]
  exprTop  : Nat := 0
  levels   : Array UInt64 := #[]
  levelTop : Nat := 0
  extra    : Array UInt32 := #[]
  extraTop : Nat := 0
  mvars    : Array MVarSlot := #[]
  mvarTop  : Nat := 0
  lmvars   : Array LevelRef := #[]
  lmvarTop : Nat := 0
  trail    : Array UInt64 := #[]
  trailTop : Nat := 0
  lctx     : Array LocalDeclEntry := #[]
  lctxTop  : Nat := 0
  nextFVar : UInt32 := 1
  deriving Repr, Inhabited

namespace MetaArena
def readExpr? (penv : PersistentEnv) (a : MetaArena) (r : ArenaRef) : Option PackedExpr :=
  if r.isNone then Option.none
  else if r.isPersistent then penv.getExpr? r.index
  else
    let idx := r.index
    if idx < a.exprTop then
      match a.exprLo[idx]?, a.exprHi[idx]? with
      | some lo, some hi => some { lo, hi }
      | _, _ => Option.none
    else Option.none

def readLevel? (penv : PersistentEnv) (a : MetaArena) (r : LevelRef) : Option PackedLevel :=
  if r.isNone then Option.none
  else if r.isPersistent then penv.getLevel? r.index
  else
    let idx := r.index
    if idx < a.levelTop then (a.levels[idx]?).map (⟨·⟩)
    else Option.none

/-- Decode an extra-words pointer where bit 31 = 0 means `PersistentEnv.extraWords`
    and bit 31 = 1 means local `MetaArena.extra`. -/
def readExtraWord? (penv : PersistentEnv) (a : MetaArena) (taggedOff : UInt32) (elemIdx : Nat := 0) : Option UInt32 :=
  let base := (taggedOff &&& 0x7FFFFFFF).toNat + elemIdx
  if (taggedOff &&& 0x80000000) == 0 then penv.getExtra? base
  else if base < a.extraTop then a.extra[base]?
  else Option.none

def getMVar? (a : MetaArena) (mvarId : UInt32) : Option MVarSlot :=
  let idx := mvarId.toNat
  if idx < a.mvarTop then a.mvars[idx]? else Option.none

def getLMVar? (a : MetaArena) (lmvarId : UInt32) : Option LevelRef :=
  let idx := lmvarId.toNat
  if idx < a.lmvarTop then a.lmvars[idx]? else Option.none
end MetaArena

structure DiscrIndex where
  tiles         : Array Tile32 := #[]
  headBuckets   : Std.HashMap UInt32 (Array Nat) := {}
  wildcardTiles : Array Nat := #[]
  deriving Inhabited

structure WhnfCache where
  slots : Array (UInt8 × UInt32 × UInt32) := #[]
  deriving Repr, DecidableEq, Inhabited, BEq

namespace WhnfCache
def init (numSlots : Nat := 256) : WhnfCache :=
  { slots := Array.replicate (Nat.max 1 numSlots) (0, 0xFFFFFFFF, 0xFFFFFFFF) }
def clear (c : WhnfCache) : WhnfCache := init c.slots.size
end WhnfCache

inductive FlatOp where
  | letLit       (dst : UInt16) (ty : LeanNative.IR.LNIRType) (lit : LeanNative.IR.LNIR0.Lit)
  | primOp       (dst : UInt16) (ty : LeanNative.IR.LNIRType) (op : LeanNative.IR.LNIR0.PrimOp) (args : Array UInt16)
  | allocObj     (dst : UInt16) (tag : UInt16) (args : Array UInt16)
  | reuseObj     (dst : UInt16) (slot : UInt16) (tag : UInt16) (args : Array UInt16)
  | rcNoop       (src : UInt16)
  | callFn       (dst : UInt16) (fnIdx : UInt32) (args : Array UInt16)
  | applyDyn     (dst : UInt16) (fnReg : UInt16) (args : Array UInt16)
  | branchCases  (scrut : UInt16) (tableOff tableLen : UInt32) (defaultPc : UInt32)
  | moveParallel (movesOff movesLen : UInt32) (targetPc : UInt32)
  | guardBranch  (cond : LeanNative.IR.LNIR0.GuardCond) (failPc : UInt32)
  | trapWhnf     (dst : UInt16) (exprReg : UInt16) (mode : TransparencyMode)
  | trapIsDefEq  (dst : UInt16) (lhsReg rhsReg : UInt16) (mode : TransparencyMode)
  | trapDiscr32  (dst : UInt16) (exprReg : UInt16)
  | trapHostRpc  (dst : UInt16) (kind : RpcKind) (argRegs : Array UInt16)
  | trapMetaM    (dst : UInt16) (op : MetaTrapOp) (argRegs : Array UInt16)
  | readRpcWord  (dst : UInt16) (idxReg : UInt16)
  | ret          (src : UInt16)
  | unreachable
  deriving Repr, Inhabited

structure BytecodeFn where
  name    : String
  arity   : UInt16
  numRegs : UInt16
  entryPc : UInt32
  codeLen : UInt32
  deriving Repr, DecidableEq, Inhabited, BEq

structure CaseBranchEntry where
  tagOrLit : UInt64
  isLit    : Bool := false
  bindsOff : UInt32 := 0
  bindsLen : UInt16 := 0
  targetPc : UInt32 := 0
  deriving Repr, DecidableEq, Inhabited, BEq

structure BytecodeModule where
  fns        : Array BytecodeFn := #[]
  fnByName   : Std.HashMap String UInt32 := {}
  code       : Array FlatOp := #[]
  caseTables : Array CaseBranchEntry := #[]
  bindRegs   : Array UInt16 := #[]
  jpMoves    : Array (UInt16 × UInt16) := #[]
  deriving Inhabited

inductive VmVal where
  | word      (bits : UInt64)
  | imm       (tag : UInt32)
  | heapRef   (slot : UInt32)
  | closure   (fnIdx : UInt32) (captured : Array VmVal)
  | arenaExpr (ref : ArenaRef)
  | unit
  deriving Repr, Inhabited, BEq

structure CallFrame where
  fnIdx    : UInt32
  returnPc : UInt32
  retReg   : UInt16
  regBase  : UInt32
  deriving Repr, DecidableEq, Inhabited, BEq

structure TrapPayload where
  resumePc    : UInt32 := 0
  dstReg      : UInt16 := 0
  lhsRef      : ArenaRef := ArenaRef.none
  rhsRef      : ArenaRef := ArenaRef.none
  mode        : TransparencyMode := .default
  rpcKind     : RpcKind := .uint64DecideEq
  rpcWords    : Array UInt64 := #[]
  metaOp      : MetaTrapOp := .metaWhnf
  metaArgRegs : Array UInt16 := #[]
  deriving Repr, DecidableEq, Inhabited, BEq

structure BytecodeVMState where
  vmId           : UInt32 := 0
  fnIdx          : UInt32 := 0
  pc             : UInt32 := 0
  regBase        : UInt32 := 0
  regs           : Array VmVal := #[]
  frames         : Array CallFrame := #[]
  objHeap        : Array (UInt16 × Array VmVal) := #[]
  objTop         : Nat := 0
  status         : VmYieldKind := .running
  trap           : TrapPayload := {}
  retVal         : VmVal := .unit
  lastRpcWitness : Array UInt64 := #[]
  deriving Repr, Inhabited

structure RpcTicket where
  vmId         : UInt32
  dstReg       : UInt16
  req          : RpcKind
  payloadWords : Array UInt64
  deriving Repr, DecidableEq, Inhabited, BEq

structure RpcResponse where
  vmId   : UInt32
  dstReg : UInt16
  result : Except String (Array UInt64)
  deriving Repr, Inhabited

structure RpcQueue where
  pending   : Array RpcTicket := #[]
  completed : Array RpcResponse := #[]
  deriving Repr, Inhabited

inductive TacticStep where
  | intro       (nameId? : Option UInt32 := Option.none)
  | intros
  | exact       (e : ArenaRef)
  | assumption
  | rfl
  | apply       (constNameId : UInt32)
  | constructor
  | rw          (symm : Bool := false)
  | simp        (maxSteps : Nat := 16)
  | cases       (hypFVarId : UInt32)
  | seq         (t1 t2 : TacticStep)
  | tryTac      (t : TacticStep)
  | first32     (branches : Array TacticStep)
  | runBytecode (fnIdx : UInt32)
  deriving Repr, Inhabited

structure ProofRolloutState where
  arena         : MetaArena
  cache         : WhnfCache
  goals         : Array GoalEntry := #[]
  rootMVar      : UInt32 := 0
  ptxVerifyMode : Bool := false
  ptxLaunches   : Nat := 0
  deriving Repr, Inhabited

structure WarpJobInit where
  jobId : UInt32
  arena : MetaArena
  vm    : BytecodeVMState
  deriving Repr, Inhabited

structure WarpSlot where
  warpId    : UInt32
  jobId     : UInt32 := 0
  arena     : MetaArena := {}
  cache     : WhnfCache := {}
  vm?       : Option BytecodeVMState := Option.none
  done      : Bool := true
  succeeded : Bool := false
  resultVal : VmVal := .unit
  deriving Repr, Inhabited

structure BatchMetrics where
  totalJobs        : Nat := 0
  completedOk      : Nat := 0
  whnfBatches      : Nat := 0
  defEqBatches     : Nat := 0
  discr32Batches   : Nat := 0
  ptxProbeLaunches : Nat := 0
  ptxQueueClaims   : Nat := 0
  hostRpcFlushes   : Nat := 0
  stolenTasks      : Nat := 0
  synthBatches     : Nat := 0
  metaTrapBatches  : Nat := 0
  deriving Repr, DecidableEq, Inhabited, BEq

structure InstanceEntrySpec where
  declId          : UInt32
  instConstNameId : UInt32
  classNameId     : UInt32
  priority        : UInt32 := 1000
  targetPattern   : ArenaRef
  numLevelParams  : UInt16 := 0
  deriving Repr, DecidableEq, Inhabited, BEq

structure ClassInstanceIndex where
  discr           : DiscrIndex := {}
  entriesByDeclId : Std.HashMap UInt32 InstanceEntrySpec := {}
  entriesByClass  : Std.HashMap UInt32 (Array InstanceEntrySpec) := {}
  classNameIds    : Array UInt32 := #[]
  deriving Inhabited

inductive SynthMemoEntry where
  | inProgress
  | solved (instRef : ArenaRef)
  | failed
  deriving Repr, DecidableEq, Inhabited, BEq

structure SynthTable where
  entries : Std.HashMap UInt64 SynthMemoEntry := {}
  deriving Inhabited

structure GpuDeviceImage where
  magic        : UInt64 := MgpuABI.magic
  numJobs      : UInt32 := 0
  numWarps     : UInt32 := 1
  stepBudget   : UInt32 := 4096
  metaFuel     : UInt32 := 256
  rawBytes     : ByteArray := ByteArray.empty
  jobArenaOffs : Array UInt32 := #[]
  deriving Inhabited

structure GpuWarpOut where
  jobId        : UInt32
  succeeded    : Bool
  retTag       : UInt8
  retBits      : UInt64
  rootMVarAssn : ArenaRef := ArenaRef.none
  arena        : MetaArena := {}
  deriving Repr, Inhabited

structure GpuDeviceResult where
  backend     : GpuBackendKind
  warps       : Array GpuWarpOut := #[]
  metrics     : BatchMetrics := {}
  rawOutBytes : ByteArray := ByteArray.empty
  deriving Inhabited

-- 13 Typed Module Contracts
structure EnvExporterOps where
  exportEnvCone    : Lean.Environment → Array Lean.Name → Nat → Except String PersistentEnv
  internExprToEnv  : PersistentEnv → Lean.Expr → Except String (PersistentEnv × ArenaRef)
  internLevelToEnv : PersistentEnv → Lean.Level → Except String (PersistentEnv × LevelRef)

structure ArenaOps where
  init           : Nat → Nat → Nat → Nat → MetaArena
  allocExpr      : MetaArena → PackedExpr → Except String (MetaArena × ArenaRef)
  allocLevel     : MetaArena → PackedLevel → Except String (MetaArena × LevelRef)
  allocExtra     : MetaArena → Array UInt32 → Except String (MetaArena × UInt32)
  mkFreshMVar    : MetaArena → ArenaRef → UInt32 → UInt32 → Except String (MetaArena × UInt32 × ArenaRef)
  mkFreshLMVar   : MetaArena → Except String (MetaArena × UInt32 × LevelRef)
  pushLocalDecl  : MetaArena → UInt32 → ArenaRef → ArenaRef → Except String (MetaArena × UInt32 × ArenaRef)
  assignMVar     : MetaArena → UInt32 → ArenaRef → Except String MetaArena
  assignLMVar    : MetaArena → UInt32 → LevelRef → Except String MetaArena
  saveState      : MetaArena → SavedCursor
  restoreState   : MetaArena → SavedCursor → MetaArena
  liftLooseBVars : PersistentEnv → MetaArena → Nat → ArenaRef → Nat → Nat → Except String (MetaArena × ArenaRef)
  instantiateRev : PersistentEnv → MetaArena → Nat → ArenaRef → Array ArenaRef → Except String (MetaArena × ArenaRef)
  abstractFVars  : PersistentEnv → MetaArena → Nat → ArenaRef → Array UInt32 → Except String (MetaArena × ArenaRef)

structure DiscrOps where
  computeTermSig64        : PersistentEnv → MetaArena → ArenaRef → UInt64
  computePatternSigMask64 : PersistentEnv → MetaArena → ArenaRef → UInt64 × UInt64
  buildDiscrIndex         : PersistentEnv → MetaArena → Array DiscrEntrySpec → DiscrIndex
  probeTile32Cpu          : Tile32 → UInt64 → UInt32
  queryCandidatesCpu      : DiscrIndex → UInt64 → Option UInt32 → Array DiscrSig64

structure WarpProbePtxOps where
  kernel          : LeanNative.CUDA.PTXKernel
  module          : LeanNative.CUDA.PTXModule
  runWarpProbePTX : Array Tile32 → UInt64 → Except String (Array WarpProbeOut)

structure WarpQueuePtxOps where
  sliceEqCopyKernel     : LeanNative.CUDA.PTXKernel
  bucketClaimKernel     : LeanNative.CUDA.PTXKernel
  runWarpSliceEqCopyPTX : Array UInt64 → Array UInt64 → Bool → Except String (Bool × Array UInt64)
  runBucketClaimPTX     : UInt32 → Nat → Nat → Except String (Array UInt32 × UInt32)

structure WhnfOps where
  normLevel    : PersistentEnv → MetaArena → Nat → LevelRef → Except String (MetaArena × LevelRef)
  isLevelDefEq : PersistentEnv → MetaArena → Nat → LevelRef → LevelRef → Except String (MetaArena × Bool)
  whnf         : PersistentEnv → MetaArena → WhnfCache → TransparencyMode → Nat → ArenaRef → Except String (MetaArena × WhnfCache × ArenaRef)

structure KernelReplayOps where
  reconstructLevel          : PersistentEnv → MetaArena → Nat → LevelRef → Except String Lean.Level
  reconstructExpr           : PersistentEnv → MetaArena → Nat → ArenaRef → Except String Lean.Expr
  verifyTheoremInLeanKernel : Lean.Environment → PersistentEnv → MetaArena → Lean.Name → List Lean.Name → Lean.Expr → ArenaRef → List Lean.Name → Except String Lean.Environment

structure BytecodeIngestOps where
  compileLNIR0Module        : LeanNative.IR.LNIR0.Module → Std.HashMap String VmYieldKind → Except String BytecodeModule
  ingestLeanDeclsToBytecode : Array (Lean.Compiler.LCNF.Decl .impure) → Std.HashMap String VmYieldKind → Except String BytecodeModule

structure HostRpcOps where
  enqueueRpc       : RpcQueue → RpcTicket → RpcQueue
  flushBatchOnHost : RpcQueue → RpcQueue
  verifyRpcWitness : RpcKind → Array UInt64 → Array UInt64 → Bool

structure DefEqOps where
  inferType : PersistentEnv → MetaArena → WhnfCache → Nat → ArenaRef → Except String (MetaArena × WhnfCache × ArenaRef)
  isDefEq   : PersistentEnv → MetaArena → WhnfCache → TransparencyMode → Nat → ArenaRef → ArenaRef → Except String (MetaArena × WhnfCache × Bool)

structure BytecodeVmOps where
  initVM         : UInt32 → UInt32 → Array VmVal → Nat → BytecodeVMState
  stepUntilYield : BytecodeModule → BytecodeVMState → Nat → Except String BytecodeVMState
  resumeVM       : BytecodeVMState → VmVal → BytecodeVMState

structure CoreTacticOps where
  execTactic : PersistentEnv → DiscrIndex → ProofRolloutState → TacticStep → Nat → Except String (ProofRolloutState × Bool)

structure WarpSchedulerOps where
  runWarpBatch : PersistentEnv → DiscrIndex → BytecodeModule → Array WarpJobInit → Nat → Bool → Nat → Except String (Array WarpSlot × BatchMetrics)

-- 6 Phase 2 Module Contracts
structure SynthInstanceOps where
  buildClassIndex : PersistentEnv → MetaArena → Array InstanceEntrySpec → ClassInstanceIndex
  isClassGoal     : PersistentEnv → MetaArena → ClassInstanceIndex → ArenaRef → Bool
  synthInstance?  : PersistentEnv → ClassInstanceIndex → MetaArena → WhnfCache → SynthTable → UInt32 → UInt32 → ArenaRef → Bool → Nat → Except String (MetaArena × WhnfCache × SynthTable × Option ArenaRef × Nat)

structure MetaABIIngestOps where
  defaultMetaExternSigs : List (String × Nat)
  rewriteMetaLNIR0      : LeanNative.IR.LNIR0.Module → Except String (LeanNative.IR.LNIR0.Module × Std.HashMap String VmYieldKind)
  compileMetaLNIR0      : LeanNative.IR.LNIR0.Module → Except String BytecodeModule
  ingestMetaEnvDecls    : Lean.Environment → Array Lean.Name → Except String BytecodeModule

structure DeviceBufferOps where
  encodeDeviceImage  : PersistentEnv → DiscrIndex → ClassInstanceIndex → BytecodeModule → Array WarpJobInit → Nat → Nat → Nat → Except String GpuDeviceImage
  decodeDeviceImage  : GpuDeviceImage → Except String (PersistentEnv × DiscrIndex × ClassInstanceIndex × BytecodeModule × Array WarpJobInit)
  decodeDeviceResult : PersistentEnv → GpuDeviceImage → GpuBackendKind → ByteArray → Except String GpuDeviceResult

structure MegaKernelEmitOps where
  portableHeaderPath          : System.FilePath
  emitCudaMegaKernelSource    : UInt32 → UInt32 → String
  emitOption2SubgroupSeamSpec : String

structure CudaDriverOps where
  detectBackend    : IO GpuBackendKind
  runPortableTile  : GpuDeviceImage → HostRpcOps → IO (Except String GpuDeviceResult)
  launchMegaKernel : GpuDeviceImage → HostRpcOps → Option GpuBackendKind → IO (Except String GpuDeviceResult)

structure ExtendedPtxOps where
  hashConsProbeKernel   : LeanNative.CUDA.PTXKernel
  trailUnwindKernel     : LeanNative.CUDA.PTXKernel
  module                : LeanNative.CUDA.PTXModule
  runHashConsProbe32PTX : Array PackedExpr → PackedExpr → Except String WarpProbeOut
  runTrailUnwindPTX     : Array UInt32 → Array UInt64 → Nat → Nat → Except String (Array UInt32)

end LeanNative.MetaGPU
