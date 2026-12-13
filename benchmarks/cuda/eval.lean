import LeanNative.CUDA.IndexedProofs

open LeanNative.CUDA

/-- Evaluate actual emitted statements on a two-block launch with a partial final block.
The initial sum and one canary on each side are included in the expected memory. -/
def runReduction (width n : Nat) : IO Unit := do
  let some m := lowerSum .sm70 width | throw (IO.userError "shape rejected")
  let some k := m.kernels.head? | throw (IO.userError "missing kernel")
  let ptr := 8 * width + 4
  let mut mem : ByteMemory := ⟨Array.replicate (ptr + 8) 0xaa⟩
  let mut acc := 123#32
  for i in [:n] do
    let x := BitVec.ofNat 32 (i * 0x9e3779b9 + 101)
    mem := (mem.storeBits (4*i) 4 (x.zeroExtend 64)).get!
    acc := acc + x
  mem := (mem.storeBits ptr 4 123#64).get!
  let expected := (mem.storeBits ptr 4 (acc.zeroExtend 64)).get!
  let params : ParamMemory := ⟨[("in_ptr", 0#64), ("out_ptr", BitVec.ofNat 64 ptr),
    ("n", BitVec.ofNat 64 n)]⟩
  match evalPTXKernel (100 * width) k ⟨2,1,1⟩ ⟨width,1,1⟩ mem params with
  | .ok actual =>
    if actual != expected then
      throw (IO.userError s!"incorrect heap for {width} threads, {n} words")
    IO.println s!"pass {width} threads, {n} words"
  | other => throw (IO.userError s!"{repr other}")

def main : IO Unit := do
  for width in [32, 64, 96, 256] do
    for n in [0, 1, width - 1, width, width + 1, 2*width - 1] do
      runReduction width n
