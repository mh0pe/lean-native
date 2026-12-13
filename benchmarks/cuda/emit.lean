import LeanNative.CUDA.PTXFixtures
def main (args : List String) : IO UInt32 :=
  LeanNative.CUDA.emitMapPTXFixtures (args.headD "ptx-out")
