import LeanNative.CUDA.WarpSliceQueue

open LeanNative.CUDA
open LeanNative.CUDA.WarpSliceQueue

#check (sliceEqCopy_copy_and_mismatch_witness :
  runWarpSliceEqCopyPTX sampleSlice sampleSlice true = .ok (true, sampleSlice) ∧
  runWarpSliceEqCopyPTX sampleSlice mutatedSlice false = .ok (false, zeroSlice32))
#check (bucketClaim_multi_cta_exhaustion_witness :
  runBucketClaimPTX 1 3 4 = .ok (#[1, 2, 0xFFFFFFFF, 0xFFFFFFFF], 5))
#check (divergentBarSliceEqCopy_barrierDivergence :
  evalPTXKernel defaultKernelFuelPerCTA divergentBarSliceEqCopyKernel
    { x := 1, y := 1, z := 1 } { x := warpSliceWords, y := 1, z := 1 }
    (ByteMemory.zeros (warpSliceWords * 24 + 8))
    { params :=
        [ ("lhs_ptr", 0#64),
          ("rhs_ptr", BitVec.ofNat 64 (warpSliceWords * 8)),
          ("dst_ptr", BitVec.ofNat 64 (warpSliceWords * 16)),
          ("out_eq_ptr", BitVec.ofNat 64 (warpSliceWords * 24)),
          ("do_copy", 0#64) ] } =
    .barrierDivergence 0)
#check (unpredicatedBucketClaim_dataRace :
  evalPTXKernel defaultKernelFuelPerCTA unpredicatedBucketClaimKernel
    { x := 4, y := 1, z := 1 } { x := warpSliceWords, y := 1, z := 1 }
    (ByteMemory.zeros 24)
    { params :=
        [ ("head_ptr", 0#64),
          ("queue_len", 3#64),
          ("out_claims_ptr", 8#64) ] } =
    .dataRace .global 8)
#print axioms sliceEqCopy_copy_and_mismatch_witness
#print axioms bucketClaim_multi_cta_exhaustion_witness
#print axioms divergentBarSliceEqCopy_barrierDivergence
#print axioms unpredicatedBucketClaim_dataRace
