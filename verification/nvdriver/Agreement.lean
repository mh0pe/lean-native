import Bridge
import Universal

namespace NvDriverProof
open LeanNative.CUDA LeanNative.CUDA.IndexedProofs
open Trusted.MirSemantics Anneal.MirWp

/-- Both Rust translations and the active PTX lane return the same word.
    This imports the original Anneal sources rebuilt with LeanNative's Lean. -/
theorem agreement (c : PTXCTAState) (seed index : Aeneas.Std.U32) :
    ∃ result : Aeneas.Std.U32,
      nv_rs_core.compute.gv100.expected_output seed index = .ok result ∧
      execProg (entryProgForBody Captured.program 0) 16
        {args := [NvDriverMir.val seed.bv, NvDriverMir.val index.bv]}
        (fun out => out = .returned ⟨NvDriverMir.val result.bv, ⟨[]⟩⟩) ∧
      runWord c (seed.bv.zeroExtend 64) (index.bv.zeroExtend 64) = .ok result.bv := by
  obtain ⟨result, rust, ptx⟩ := rust_to_ptx c seed index
  refine ⟨result, rust, ?_, ptx⟩
  have h : word seed.bv index.bv = result.bv := by
    rw [emitted_word] at ptx
    simpa [BitVec.truncate, BitVec.zeroExtend] using ptx
  rw [← h]
  exact NvDriverMir.all_words seed.bv index.bv

#print axioms agreement
end NvDriverProof
