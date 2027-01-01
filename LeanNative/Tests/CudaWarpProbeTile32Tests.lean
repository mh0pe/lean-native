import LeanNative.CUDA.WarpProbeTile32

open LeanNative.CUDA
open LeanNative.CUDA.WarpProbeTile32

#check (warpProbeTile32_agrees_with_scalar_witness :
  runWarpProbeTile32PTX #[witnessTile0, witnessTile1] witnessQuery =
    .ok #[probeTile32Scalar witnessTile0 witnessQuery,
          probeTile32Scalar witnessTile1 witnessQuery])
#check (warpProbeTile32_oversized_rejected :
  (runWarpProbeTile32PTX #[oversizedTile33] 0).isOk = false)
#check (unpredicatedWarpProbeTile32_dataRace :
  evalPTXKernel 2048 unpredicatedWarpProbeTile32Kernel
    { x := 1, y := 1, z := 1 } { x := 32, y := 1, z := 1 }
    witnessRaceMem witnessRaceParams = .dataRace .global 512)
#print axioms warpProbeTile32_agrees_with_scalar_witness
#print axioms warpProbeTile32_oversized_rejected
#print axioms unpredicatedWarpProbeTile32_dataRace
