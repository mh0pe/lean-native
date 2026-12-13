-- Copyright 2026 The Fuchsia Authors
--
-- Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
-- <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
-- license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
-- This file may not be copied, modified, or distributed except according to
-- those terms.
-- Adapted from Anneal's v1_sysroot stability test for the captured nvdriver body.

import Captured
import Anneal.MirWp

namespace NvDriverMir
open Trusted.MirAst Trusted.MirSemantics Anneal.MirWp

set_option maxHeartbeats 4000000
set_option maxRecDepth 16000

private def wide (x : BitVec 32) := BitVec.ofNat 128 x.toNat
private theorem mod_nat (x : BitVec 32) : x.toNat % 2^128 = x.toNat :=
  Nat.mod_eq_of_lt (Nat.lt_trans x.isLt (by decide))
private theorem wide_nat (x : BitVec 32) : (wide x).toNat = x.toNat := mod_nat x
def val (x : BitVec 32) : Val := .scalar ⟨.i32, false, wide x⟩
private theorem fits (x : BitVec 32) : (wide x).toNat < intWidthModulus .i32 := by
  rw [wide_nat]
  exact x.isLt

private theorem valid (x : BitVec 32) : checkVal (val x) (.int .i32 false) = true :=
  checkVal_int_iff.mpr ⟨_, rfl, truncateBits_of_toNat_lt (fits x)⟩

private def live (v : Val) := LocalSlot.immediate (some v)
private def empty := LocalSlot.immediate none
private noncomputable def frame (b pc : Nat) (ls : List LocalSlot) (m := entryMemory) : State :=
  {frames := [{defId := 0, blockIdx := b, stmtIdx := pc, locals := ls}],
    callerMem := ⟨[]⟩, mem := m}

private noncomputable def put (b pc dst : Nat) (ls : List LocalSlot) (v : Val) : StepResult State TerminalOut :=
  match writePlace ls entryMemory dst (.int .i32 false) v with
  | .error k => .fault k
  | .ok (next, m) => .step (frame b pc next m)

private theorem put_ok (b pc dst : Nat) (ls ls' : List LocalSlot) (x : BitVec 32)
    (h : Trusted.MirSemantics.getElem? ls dst = some empty)
    (hs : Trusted.MirSemantics.setElem? ls dst (live (val x)) = some ls') :
    put b pc dst ls (val x) = .step (frame b pc ls') := by
  unfold put writePlace
  rw [ite_bool_false (by rw [valid]; rfl), h]
  unfold empty
  unfold live at hs
  rw [hs]

private theorem mul_eq (x y : BitVec 32) :
    evalBinOp .mul (val x) (val y) = .ok (val (x*y)) := by
  rw [show evalBinOp .mul (val x) (val y) = _ from
    evalBinOp_mul_unsigned_eq .i32 (fits x) (fits y)]
  rw [wide_nat, wide_nat]
  unfold val wide
  rw [BitVec.toNat_mul]
  rfl

private noncomputable def xorVal (x y : BitVec 32) : Val :=
  .scalar ⟨.i32, false, truncateBits .i32
    (bvXor (truncateBits .i32 (wide x)) (truncateBits .i32 (wide y)))⟩

private theorem xor_eq (x y : BitVec 32) : xorVal x y = val (x ^^^ y) := by
  unfold xorVal
  rw [truncateBits_of_toNat_lt (fits x), truncateBits_of_toNat_lt (fits y)]
  have h : bvXor (wide x) (wide y) = wide (x ^^^ y) := by
    unfold bvXor
    rw [wide_nat, wide_nat]
    unfold wide
    rw [BitVec.toNat_xor]
    rfl
  rw [h, truncateBits_of_toNat_lt (fits (x ^^^ y))]
  rfl

/-- Captured MIR v1 executes the expected wrapping arithmetic for all seeds and indices. -/
theorem all_words (s i : BitVec 32) :
    execProg (entryProgForBody Captured.program 0) 16 {args := [val s, val i]}
      (fun out => out = .returned ⟨val (s ^^^ (i * 0x9e3779b9#32)), ⟨[]⟩⟩) := by
  let p := entryProgForBody Captured.program 0
  let a := live (val s)
  let b := live (val i)
  let k := 0x9e3779b9#32
  let prod := i * k
  let r := live (val (s ^^^ prod))
  have args : ValidEntryArgs Captured.body_0 [val s, val i] := by
    change checkArgsMatch [val s, val i] [.int .i32 false, .int .i32 false] = true
    simp only [checkArgsMatch, valid, Bool.and_true]
  have init : initState p {args := [val s, val i]} =
      .ok (frame 0 0 [empty,a,b,.dead,.dead,.dead]) :=
    initState_entryProgForBody (p := Captured.program) (defId := 0)
      (body := Captured.body_0) rfl rfl args
  unfold execProg
  rw [init]
  refine stepV1_exec_step (s' := frame 0 1 [empty,a,b,empty,.dead,.dead]) rfl ?_
  refine stepV1_exec_step (s' := frame 0 2 [empty,a,b,a,.dead,.dead])
    (put_ok 0 2 3 [empty,a,b,empty,.dead,.dead] [empty,a,b,a,.dead,.dead] s rfl rfl) ?_
  refine stepV1_exec_step (s' := frame 0 3 [empty,a,b,a,empty,.dead]) rfl ?_
  refine stepV1_exec_step (s' := frame 0 4 [empty,a,b,a,empty,empty]) rfl ?_
  refine stepV1_exec_step (s' := frame 0 5 [empty,a,b,a,empty,b])
    (put_ok 0 5 5 [empty,a,b,a,empty,empty] [empty,a,b,a,empty,b] i rfl rfl) ?_
  refine stepV1_sysrootNum_exec_ok (body := Captured.body_0)
    (v1 := val i) (v2 := val k) (resVal := val prod)
    (callerLocals1 := [empty,a,b,a,empty,empty])
    (callerLocals2 := [empty,a,b,a,live (val prod),empty])
    (oldOpt := none)
    rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl
    (mul_eq i k) (valid prod) rfl ?_
  refine stepV1_exec_step (s' := frame 1 1 [empty,a,b,a,live (val prod),.dead]) rfl ?_
  refine stepV1_exec_step (s' := frame 1 2 [r,a,b,empty,empty,.dead]) ?_ ?_
  · change put 1 2 0 [empty,a,b,empty,empty,.dead] (xorVal s prod) = _
    rw [xor_eq]
    exact put_ok 1 2 0 _ _ (s ^^^ prod) rfl rfl
  refine stepV1_exec_step (s' := frame 1 3 [r,a,b,empty,.dead,.dead]) rfl ?_
  refine stepV1_exec_step (s' := frame 1 4 [r,a,b,.dead,.dead,.dead]) rfl ?_
  exact stepV1_exec_done rfl rfl

#print axioms all_words
end NvDriverMir
