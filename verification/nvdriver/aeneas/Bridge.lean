import ExpectedOutput
import LeanNative.CUDA.IndexedProofs

namespace NvDriverProof
open Aeneas Aeneas.Std
open LeanNative.CUDA LeanNative.CUDA.IndexedProofs

/-- Both operands are unrestricted u32s. The Rust call succeeds and the three
    emitted arithmetic instructions produce its returned bit pattern. -/
theorem rust_to_ptx (c : PTXCTAState) (seed index : U32) :
    ∃ result : U32, nv_rs_core.compute.gv100.expected_output seed index = .ok result ∧
      runWord c (seed.bv.zeroExtend 64) (index.bv.zeroExtend 64) = .ok result.bv := by
  refine ⟨⟨word seed.bv index.bv⟩, ?_, ?_⟩
  · simp [nv_rs_core.compute.gv100.expected_output, Aeneas.Std.core.num.U32.wrapping_mul, UScalar.wrapping_mul, Aeneas.Std.lift, word]
    rfl
  rw [emitted_word]
  simp [BitVec.zeroExtend, BitVec.truncate]

#print axioms rust_to_ptx
end NvDriverProof
