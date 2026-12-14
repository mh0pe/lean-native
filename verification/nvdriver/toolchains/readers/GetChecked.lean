import Std

/- Standalone model for the seven external declarations in Get.lean and
   the imported operations used by its four local definitions. The checked
   offset ranges over Nat including every representable Rust usize. -/
namespace nv_rs_core

abbrev Std.Usize := Nat
abbrev Std.U8 := UInt8
abbrev Std.U16 := UInt16
abbrev Std.U32 := UInt32
abbrev Std.U64 := UInt64
abbrev Slice (α : Type) := List α
abbrev Array (α : Type) (n : Nat) := {xs : List α // xs.length = n}
abbrev Result (α : Type) := Except Unit α
abbrev ok {α : Type} (x : α) : Result α := .ok x

structure From where
  start : Nat

def core.slice.index.SliceIndexRangeFromUsizeSlice (T : Type) := T

def core.slice.Slice.get (T : Type) (xs : Slice T) (r : From) :
    Result (Option (Slice T)) :=
  ok (if r.start ≤ xs.length then some (xs.drop r.start) else none)

inductive core.ops.control_flow.ControlFlow (E T : Type) where
  | Continue (x : T)
  | Break (err : E)

def core.option.Option.Insts.CoreOpsTry_traitTry.branch {T : Type} (o : Option T) :
    Result (core.ops.control_flow.ControlFlow (Option Empty) T) :=
  match o with
  | some x => ok (.Continue x)
  | none => ok (.Break none)

def core.option.Option.Insts.CoreOpsTry_traitFromResidualOptionNever.from_residual
    (T : Type) : Option Empty → Result (Option T)
  | none => ok none
  | some e => nomatch e

def core.slice.Slice.first_chunk {T : Type} (n : Nat) (xs : Slice T) :
    Result (Option (Array T n)) :=
  ok (if h : n ≤ xs.length then some ⟨xs.take n, by simp [List.length_take, h]⟩ else none)

def core.marker.CopyU8 : Unit := ()
def Array.Insts.CoreMarkerCopy (_ : Nat) (_ : Unit) : Unit := ()
def core.option.OptionShared0T.copied {T : Type} (_ : Unit) (o : Option T) := ok o

structure Once (A B : Type) where
  call : (A → Result B) → A → Result B

def core.option.Option.map {A B : Type} (inst : Once A B) (o : Option A)
    (f : A → Result B) : Result (Option B) :=
  match o with
  | some x => do return some (← inst.call f x)
  | none => ok none

def P.Insts.CoreOpsFunctionFnOnceTupleArrayU82U16 : Once (Array UInt8 2) UInt16 :=
  ⟨fun f x => f x⟩
def P.Insts.CoreOpsFunctionFnOnceTupleArrayU84U32 : Once (Array UInt8 4) UInt32 :=
  ⟨fun f x => f x⟩
def P.Insts.CoreOpsFunctionFnOnceTupleArrayU88U64 : Once (Array UInt8 8) UInt64 :=
  ⟨fun f x => f x⟩

def little (xs : List UInt8) : Nat :=
  xs.foldr (fun b rest => b.toNat + 256 * rest) 0

def core.num.U16.from_le_bytes (x : Array UInt8 2) := (little x.val).toUInt16
def core.num.U32.from_le_bytes (x : Array UInt8 4) := (little x.val).toUInt32
def core.num.U64.from_le_bytes (x : Array UInt8 8) := (little x.val).toUInt64

-- BEGIN EXTRACT
def le.get.array
  (N : Std.Usize) (bytes : Slice Std.U8) (off : Std.Usize) :
  Result (Option (Array Std.U8 N))
  := do
  let o ←
    core.slice.Slice.get (core.slice.index.SliceIndexRangeFromUsizeSlice
      Std.U8) bytes { start := off }
  let cf ← core.option.Option.Insts.CoreOpsTry_traitTry.branch o
  match cf with
  | core.ops.control_flow.ControlFlow.Continue val =>
    let o1 ← core.slice.Slice.first_chunk N val
    core.option.OptionShared0T.copied (Array.Insts.CoreMarkerCopy N
      core.marker.CopyU8) o1
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.option.Option.Insts.CoreOpsTry_traitFromResidualOptionNever.from_residual
      (Array Std.U8 N) residual

/-- [nv_rs_core::le::get::u16]:
    Source: 'src/nvidia/src/le.rs', lines 45:4-47:5 -/
def le.get.u16
  (bytes : Slice Std.U8) (off : Std.Usize) : Result (Option Std.U16) := do
  let o ← le.get.array 2 bytes off
  let f := fun a => ok (core.num.U16.from_le_bytes a)
  core.option.Option.map P.Insts.CoreOpsFunctionFnOnceTupleArrayU82U16 o f

/-- [nv_rs_core::le::get::u32]:
    Source: 'src/nvidia/src/le.rs', lines 51:4-53:5 -/
def le.get.u32
  (bytes : Slice Std.U8) (off : Std.Usize) : Result (Option Std.U32) := do
  let o ← le.get.array 4 bytes off
  let f := fun a => ok (core.num.U32.from_le_bytes a)
  core.option.Option.map P.Insts.CoreOpsFunctionFnOnceTupleArrayU84U32 o f

/-- [nv_rs_core::le::get::u64]:
    Source: 'src/nvidia/src/le.rs', lines 57:4-59:5 -/
def le.get.u64
  (bytes : Slice Std.U8) (off : Std.Usize) : Result (Option Std.U64) := do
  let o ← le.get.array 8 bytes off
  let f := fun a => ok (core.num.U64.from_le_bytes a)
  core.option.Option.map P.Insts.CoreOpsFunctionFnOnceTupleArrayU88U64 o f

-- END EXTRACT

private theorem read_spec (n : Nat) (xs : List UInt8) (off : Nat) :
    le.get.array n xs off = ok
      (if h : off + n ≤ xs.length then
        some ⟨(xs.drop off).take n, by
          rw [List.length_take, List.length_drop, Nat.min_eq_left (by omega)]⟩
       else none) := by
  unfold le.get.array core.slice.Slice.get
  dsimp only [Std.Usize, Std.U8, Slice]
  by_cases h : off ≤ xs.length
  · erw [ite_eq_left h]
    change (do
      let o ← core.slice.Slice.first_chunk n (xs.drop off)
      core.option.OptionShared0T.copied () o) = _
    unfold core.slice.Slice.first_chunk
    by_cases k : n ≤ (xs.drop off).length
    · have hn : off + n ≤ xs.length := by rw [List.length_drop] at k; omega
      rw [dite_eq_left k, dite_eq_left hn]
      rfl
    · have hn : ¬ off + n ≤ xs.length := by rw [List.length_drop] at k; omega
      rw [dite_eq_right k, dite_eq_right hn]
      rfl
  · have hn : ¬ off + n ≤ xs.length := by omega
    erw [ite_eq_right h, dite_eq_right hn]
    rfl

theorem checked_u16 (xs : List UInt8) (off : Nat) :
    le.get.u16 xs off = ok
      (if off + 2 ≤ xs.length then some (little ((xs.drop off).take 2)).toUInt16
       else none) := by
  unfold le.get.u16
  rw [read_spec]
  by_cases h : off + 2 ≤ xs.length
  · rw [dite_eq_left h, ite_eq_left h]
    rfl
  · rw [dite_eq_right h, ite_eq_right h]
    rfl

#print axioms checked_u16

theorem checked_u32 (xs : List UInt8) (off : Nat) :
    le.get.u32 xs off = ok
      (if off + 4 ≤ xs.length then some (little ((xs.drop off).take 4)).toUInt32
       else none) := by
  unfold le.get.u32
  rw [read_spec]
  by_cases h : off + 4 ≤ xs.length
  · rw [dite_eq_left h, ite_eq_left h]
    rfl
  · rw [dite_eq_right h, ite_eq_right h]
    rfl

#print axioms checked_u32

theorem checked_u64 (xs : List UInt8) (off : Nat) :
    le.get.u64 xs off = ok
      (if off + 8 ≤ xs.length then some (little ((xs.drop off).take 8)).toUInt64
       else none) := by
  unfold le.get.u64
  rw [read_spec]
  by_cases h : off + 8 ≤ xs.length
  · rw [dite_eq_left h, ite_eq_left h]
    rfl
  · rw [dite_eq_right h, ite_eq_right h]
    rfl

#print axioms checked_u64

end nv_rs_core
