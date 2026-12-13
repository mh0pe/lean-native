import Trusted.MirSemantics.CoreContracts

open Trusted.MirAst Trusted.MirSemantics

namespace Nvdriver.Widen

private theorem trunc_eq (w : IntWidth) (x : BitVec 128) :
    (truncateBits w x).toNat = x.toNat % 2 ^ w.bitWidth := by
  have pos : 0 < w.bitWidth := by cases w <;> decide
  have bound : w.bitWidth ≤ 128 := by cases w <;> decide
  have h : w.bitWidth - 1 - 0 + 1 = w.bitWidth := by omega
  simp only [truncateBits, bvExtractLsb, bvExtractLsb', bvZeroExtend,
    BitVec.toNat_ofNat, h]
  apply Nat.mod_eq_of_lt
  exact Nat.lt_of_lt_of_le (Nat.mod_lt _ (Nat.two_pow_pos _))
    (Nat.pow_le_pow_right (by decide) bound)

private theorem widen_bits (a b : IntWidth) (x : BitVec 128)
    (h : a.bitWidth < b.bitWidth) :
    truncateBits b (BitVec.ofNat 128 (truncateBits a x).toNat) = truncateBits a x := by
  apply BitVec.eq_of_toNat_eq
  rw [trunc_eq, BitVec.toNat_ofNat, Nat.mod_eq_of_lt (BitVec.isLt _), trunc_eq]
  exact Nat.mod_eq_of_lt (Nat.lt_of_lt_of_le (Nat.mod_lt _ (Nat.two_pow_pos _))
    (Nat.pow_le_pow_right (by decide) (Nat.le_of_lt h)))

set_option maxHeartbeats 2400000
/-- Each accepted unsigned widening has the result of the checked MIR cast
and leaves memory unchanged. The carrier may contain arbitrary high bits. -/
theorem matches_cast (a b : IntWidth) (x : BitVec 128) (m : MemoryState)
    (h : a.bitWidth < b.bitWidth) :
    execCoreContractOpInfallible m (.uintFrom a b)
        [(.int a false, .scalar ⟨a, false, x⟩)] (.int b false) =
      (evalIntToIntCast (.scalar ⟨a, false, x⟩) (.int b false)).map (fun v => (v, m)) := by
  have ha : IntWidth.beq a a = true := by cases a <;> rfl
  have hb : MirTy.beq (.int b false) (.int b false) = true := by cases b <;> rfl
  change (if !IntWidth.beq a a || !IntWidth.beq a a || false ||
          a.bitWidth >= b.bitWidth || !MirTy.beq (.int b false) (.int b false) then
        Except.error FaultKind.unsupported
      else
        Except.ok (Val.scalar ⟨b, false, truncateBits a x⟩, m)) = _
  simp [evalIntToIntCast, intLikeBits, ha, hb,
    Nat.not_le.mpr h, Except.map]
  simpa using (widen_bits a b x h).symm

#print axioms matches_cast
end Nvdriver.Widen
