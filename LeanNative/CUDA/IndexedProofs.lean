import LeanNative.CUDA.Eval
import LeanNative.CUDA.Indexed

namespace LeanNative.CUDA
namespace IndexedProofs

set_option maxHeartbeats 5000000
set_option maxRecDepth 8000

/-- Execute a straight-line slice with the same instruction evaluator as the SIMT model.
The slice contains only unpredicated instructions and has no branch or barrier. -/
def runSlice (cta : PTXCTAState) (th : PTXThreadState) (dst : String) :
    List PTXStmt → PTXOutcome (BitVec 64)
  | [] => th.regs.readScalarChecked dst
  | .instr none ins :: rest =>
    (execNonBarrierInstr [] cta th ins).bind fun r =>
      runSlice { cta with globalMem := r.2.1, sharedMem := r.2.2.1, epochLog := r.2.2.2 } r.1 dst rest
  | _ => .invalidOperand "unexpected statement"

def oldIndex : List PTXStmt :=
  [ .instr none (.mov .u32 "%idx0" (.sreg .ctaidX))
  , .instr none (.cvt .none .u64 .u32 "%rd3" (.reg "%idx0"))
  , .instr none (.mov .u32 "%idx0" (.sreg .ntidX))
  , .instr none (.cvt .none .u64 .u32 "%rd4" (.reg "%idx0"))
  , .instr none (.mov .u32 "%idx0" (.sreg .tidX))
  , .instr none (.cvt .none .u64 .u32 "%rd5" (.reg "%idx0"))
  , .instr none (.mul .lo .u64 "%rd6" (.reg "%rd3") (.reg "%rd4"))
  , .instr none (.add .none .u64 "%rd7" (.reg "%rd6") (.reg "%rd5")) ]

def coord (x : Nat) := BitVec.ofNat 64 x &&& 0xffffffff#64

theorem old_index_result (c : PTXCTAState) (t : Dim3) :
    runSlice c {tid := t} "%rd7" oldIndex =
      .ok (coord c.ctaId.x * coord c.blockDim.x + coord t.x) := by
  change PTXOutcome.ok ((coord c.ctaId.x &&& 0xffffffff#64) *
    (coord c.blockDim.x &&& 0xffffffff#64) + (coord t.x &&& 0xffffffff#64)) = _
  simp [coord, BitVec.and_assoc]

theorem new_index_result (c : PTXCTAState) (t : Dim3) :
    runSlice c {tid := t} "%rd7" (mapIndexGuard.take 5) =
      .ok (coord c.ctaId.x * coord c.blockDim.x + coord t.x) := by
  change PTXOutcome.ok ((coord c.ctaId.x &&& 0xffffffff#64) *
    (coord c.blockDim.x &&& 0xffffffff#64) + (coord t.x &&& 0xffffffff#64)) = _
  simp [coord, BitVec.and_assoc]

theorem index_equivalence (c : PTXCTAState) (t : Dim3) :
    runSlice c {tid := t} "%rd7" (mapIndexGuard.take 5) =
      runSlice c {tid := t} "%rd7" oldIndex :=
  (new_index_result c t).trans (old_index_result c t).symm

def word (seed i : BitVec 32) := seed ^^^ (i * 0x9e3779b9#32)

theorem word_low (seed i : BitVec 64) :
    (seed ^^^ (i * 0x9e3779b9#64)).truncate 32 =
      word (seed.truncate 32) (i.truncate 32) := by
  simp [word, BitVec.truncate, BitVec.setWidth_xor]
  exact BitVec.setWidth_mul _ _ (by decide)

theorem offset_in_bounds (base n i : Nat) (valid : validWords base n) (active : i < n) :
    (base + 4*i) % 4 = 0 ∧ base + 4*i + 4 ≤ base + 4*n ∧ base + 4*i < 2^64 := by
  simp [validWords] at valid
  omega

theorem no_alias (base i j : Nat) (h : i < j) : base + 4*i + 4 ≤ base + 4*j := by omega

theorem reject_redefinition : lowerIndexedKernel "bad" (.letOp 0 (.scalar .i32)
    (.mul .i32) [0,1] (.ret 0)) = none := by decide +kernel

theorem reject_unbound : lowerIndexedKernel "bad" (.ret 7) = none := by decide +kernel

theorem reject_partial_warp : lowerSum .sm80 33 = none := by decide +kernel


/-- Obtain exactly the three body instructions from the lowering. An active
lane has already satisfied the common predicate. Refuse any other guard. -/
def activeSlice : List PTXStmt → List PTXStmt
  | .instr (some g) i :: tail =>
    if g = mapLaneGuard then .instr none i :: activeSlice tail else []
  | _ => []

def helloSteps : List PTXStmt :=
  match lowerIndexedBody [0,1] nvHelloBody with
  | some (steps, 4) => activeSlice steps
  | _ => []

def runWord (c : PTXCTAState) (seed i : BitVec 64) :=
  let regs := (PTXRegFile.empty.setScalarRaw "%r0" i).setScalarRaw "%r1" seed
  (runSlice c {tid := ⟨0,0,0⟩, regs} "%r4" helloSteps).bind fun value =>
    .ok (value.truncate 32)

theorem emitted_word (c : PTXCTAState) (seed i : BitVec 64) :
    runWord c seed i = .ok (word (seed.truncate 32) (i.truncate 32)) := by
  change PTXOutcome.ok (((seed ^^^ ((((i &&& 0xffffffff#64) * 0x9e3779b9#64) &&&
    0xffffffff#64))) &&& 0xffffffff#64).truncate 32) = _
  simp [word, BitVec.truncate, BitVec.setWidth_mul _ _ (show 32 ≤ 64 by decide),
    show ∀ x : BitVec 32, x &&& 0xffffffff#32 = x from fun _ => BitVec.and_allOnes]

/-- The actual multi-CTA evaluator must leave the fourth sentinel intact.
The third lane has a wrapped product and comes from a different CTA. -/
def helloWitness : Option (List (Option (BitVec 64))) := do
  let k ← lowerIndexedKernel "native_hello" nvHelloBody
  let .ok m := evalPTXKernel 100 k ⟨2,1,1⟩ ⟨2,1,1⟩
    ⟨Array.replicate 16 0xaa⟩ ⟨[("out_ptr", 0#64), ("seed", 1#64), ("n", 3#64)]⟩
    | none
  return [0,4,8,12].map fun x => m.loadBits x 4

theorem hello_witness : helloWitness =
    some [some 1#64, some 0x9e3779b8#64, some 0x3c6ef373#64, some 0xaaaaaaaa#64] := by
  decide +kernel

/-- List the source lanes reaching a given lane after butterfly exchanges,
starting from the last exchange and tracing both summands. -/
def contributors : List Nat → Nat → List Nat
  | [], lane => [lane]
  | d :: ds, lane => contributors ds lane ++ contributors ds (lane ^^^ d)

theorem lane_zero_all : contributors warpDistances.reverse 0 = List.range 32 := by decide +kernel

def butterfly (f : Nat → BitVec 32) : List Nat → Nat → BitVec 32
  | [], lane => f lane
  | d :: ds, lane => butterfly f ds lane + butterfly f ds (lane ^^^ d)

def total (f : Nat → BitVec 32) (xs : List Nat) : BitVec 32 :=
  xs.foldr (fun i acc => f i + acc) 0

theorem total_append (f : Nat → BitVec 32) (xs ys : List Nat) :
    total f (xs ++ ys) = total f xs + total f ys := by
  induction xs with
  | nil => simp [total]
  | cons a xs ih =>
    change f a + total f (xs ++ ys) = (f a + total f xs) + total f ys
    rw [ih, BitVec.add_assoc]

theorem butterfly_total (f : Nat → BitVec 32) (ds : List Nat) (lane : Nat) :
    butterfly f ds lane = total f (contributors ds lane) := by
  induction ds generalizing lane with
  | nil => simp [butterfly, total, contributors]
  | cons d ds ih => simp only [butterfly, contributors, total_append, ih]

theorem warp_sum (f : Nat → BitVec 32) :
    butterfly f warpDistances.reverse 0 = total f (List.range 32) := by
  rw [butterfly_total, lane_zero_all]

theorem atomic_order (x a b : BitVec 32) : (x+a)+b = (x+b)+a := by
  rw [BitVec.add_assoc, BitVec.add_comm a b, BitVec.add_assoc]


theorem bounded_index (blocks threads block tid : Nat)
    (sel : fitsIndex32 blocks threads) (hb : block < blocks) (ht : tid < threads) :
    block * threads + tid < 2^32 := by
  simp [fitsIndex32] at sel
  have h := Nat.mul_le_mul_right threads hb
  rw [Nat.succ_mul] at h
  omega

theorem no_index_wrap (blocks threads block tid : Nat)
    (sel : fitsIndex32 blocks threads) (hb : block < blocks) (ht : tid < threads) :
    (BitVec.ofNat 32 block * BitVec.ofNat 32 threads + BitVec.ofNat 32 tid).toNat =
    block * threads + tid := by
  rw [← BitVec.ofNat_mul, ← BitVec.ofNat_add, BitVec.toNat_ofNat]
  exact Nat.mod_eq_of_lt (bounded_index blocks threads block tid sel hb ht)

theorem padded_launch_falls_back :
    planIndexed .sm89 "x" nvHelloBody 4194305 1024 =
    indexedModule .sm89 "x" nvHelloBody := by rfl

theorem exact_limit_allowed : fitsIndex32 4194304 1024 = true := by decide

theorem bounded_hello_witness :
    (do
      let m ← planIndexed .sm89 "x" nvHelloBody 2 2
      let k ← m.kernels.head?
      let .ok out := evalPTXKernel 100 k ⟨2,1,1⟩ ⟨2,1,1⟩
        ⟨Array.replicate 16 0xaa⟩ ⟨[("out_ptr", 0#64), ("seed", 1#64), ("n", 3#64)]⟩
        | none
      return [0,4,8,12].map fun x => out.loadBits x 4) = helloWitness := by
  decide +kernel


/-- The last warp uses one partial sum per real warp. Each unused lane
    contributes zero. A tail element is represented by zero in f itself. -/
def partials (f : Nat → BitVec 32) (warps w : Nat) : BitVec 32 :=
  if w < warps then butterfly (fun j => f (w*32+j)) warpDistances.reverse 0 else 0

theorem total_succ (f : Nat → BitVec 32) (n : Nat) :
    total f (List.range (n+1)) = total f (List.range n) + f n := by
  rw [List.range_succ, total_append]
  simp [total]

theorem sum_rows (f : Nat → BitVec 32) (w n : Nat) :
    total f (List.range (w*32+n)) =
      total f (List.range (w*32)) + total (fun i => f (w*32+i)) (List.range n) := by
  induction n with
  | zero => simp [total]
  | succ n ih =>
    rw [← Nat.add_assoc, total_succ, ih, total_succ _ n, BitVec.add_assoc]

theorem sum_partials (f : Nat → BitVec 32) (warps n : Nat) :
    total (partials f warps) (List.range n) =
      total f (List.range (min n warps * 32)) := by
  induction n with
  | zero => simp [total]
  | succ n ih =>
    rw [total_succ, ih, partials]
    split
    · next h =>
      rw [Nat.min_eq_left (by omega : n ≤ warps), Nat.min_eq_left h, Nat.succ_mul,
        sum_rows, warp_sum]
    · next h =>
      rw [Nat.min_eq_right (by omega : warps ≤ n),
        Nat.min_eq_right (by omega : warps ≤ n+1)]
      simp

theorem block_sum (f : Nat → BitVec 32) (warps : Nat) (h : warps ≤ 32) :
    butterfly (partials f warps) warpDistances.reverse 0 =
      total f (List.range (warps*32)) := by
  rw [warp_sum, sum_partials, Nat.min_eq_right h]

theorem atomic_permutation (f : Nat → BitVec 32) {xs ys : List Nat}
    (h : List.Perm xs ys) : total f xs = total f ys := by
  induction h with
  | nil => rfl
  | cons x _ ih => exact congrArg (fun v => f x + v) ih
  | swap a b xs =>
    change f b + (f a + total f xs) = f a + (f b + total f xs)
    rw [← BitVec.add_assoc, BitVec.add_comm (f b) (f a), BitVec.add_assoc]
  | trans _ _ ih jh => exact ih.trans jh

theorem map_padded_fallback :
    planMap .sm70 "d" mapDoubleShape 4194305 1024 =
    lowerMapModule "d" mapDoubleShape := by rfl

theorem map_bounded_witness :
    (do
      let m ← planMap .sm70 "d" mapDoubleShape 2 2
      let k ← m.kernels.head?
      let .ok out := evalPTXKernel 100 k ⟨2,1,1⟩ ⟨2,1,1⟩
        ⟨Array.replicate 32 0xaa⟩ ⟨[("in_ptr", 0#64), ("out_ptr", 16#64), ("n", 3#64)]⟩
        | none
      return [16,20,24,28].map fun x => out.loadBits x 4) =
      some [some 0x55555554#64, some 0x55555554#64, some 0x55555554#64,
        some 0xaaaaaaaa#64] := by decide +kernel

def boundedSteps : List PTXStmt :=
  match planIndexed .sm89 "x" nvHelloBody 2 2 with
  | some { kernels := [k], .. } => k.body.take 5
  | _ => []

/-- Read the low index from the actual prefix of the specialized kernel. -/
theorem bounded_index_exec (c : PTXCTAState) (t : Dim3) (n : BitVec 64) :
    runSlice {c with paramMem := ⟨[("n",n)]⟩} {tid := t} "%r0" boundedSteps =
    .ok ((coord c.ctaId.x * coord c.blockDim.x + coord t.x) &&& 0xffffffff#64) := by
  change PTXOutcome.ok ((((coord c.ctaId.x &&& 0xffffffff#64) *
      (coord c.blockDim.x &&& 0xffffffff#64)) &&& 0xffffffff#64) +
      (coord t.x &&& 0xffffffff#64) &&& 0xffffffff#64) = _
  have low (x y : BitVec 64) : ((x &&& 0xffffffff#64) + y) &&& 0xffffffff#64 =
      (x + y) &&& 0xffffffff#64 := by
    have mask (z : BitVec 64) : z &&& 0xffffffff#64 = (z.setWidth 32).setWidth 64 :=
      (BitVec.and_setWidth_allOnes 32 32 z).trans (by apply BitVec.eq_of_toNat_eq; simp; omega)
    rw [mask, mask, mask, BitVec.setWidth_add _ _ (by decide), BitVec.setWidth_add x y (by decide)]
    simp
  simp only [coord, BitVec.and_assoc]
  simp [low]

end IndexedProofs
end LeanNative.CUDA
