# CUDA lowering on a Colab L4

The bounded kernel generated the same 32-bit words as the pinned nvdriver workload.
It used eight registers per thread, matching the NVCC and LLVM controls. The bounded
map used ten, down from twelve in the upstream map. The default wide map used
fourteen. Its shorter PTX sequence did not deliver a consistent throughput gain.

## Results

The table reports the median of three trial medians in microseconds per launch.
Each trial used 31 randomized samples of 40 consecutive launches per kernel per
size, with five warmup launches. All three trials used a shared NVIDIA L4, driver
580.82.07, CUDA 13.0 and CuPy 14.0.1. All three reported 100% utilization
just before timing. Relative timings can vary with other work on this GPU.
Small differences do not establish a winner.

| Workload | Path | Registers | 1,048,576 words | 8,388,621 words |
|---|---|---:|---:|---:|
| Double input | [Upstream map](reference/map_double.ptx) | 12 | 8.115 | 562.842 |
| Double input | New wide index | 14 | 8.064 | 561.050 |
| Double input | Checked 32-bit index | 10 | 7.782 | 562.381 |
| Generate output | [nvdriver C++](reference/native_hello.cu) with NVCC | 8 | 5.555 | 39.373 |
| Generate output | [LLVM NVPTX](llvm_ref.py) | 8 | 5.632 | 39.987 |
| Generate output | LeanNative wide | 10 | 6.144 | 41.446 |
| Generate output | LeanNative bounded | 8 | 5.555 | 39.194 |
| Sum input | 32 threads | 12 | 24.243 | 379.187 |
| Sum input | 96 threads | 13 | 10.829 | 134.528 |
| Sum input | 256 threads | 13 | 9.856 | 136.218 |
| Sum input | 1,024 threads | 13 | 14.720 | 238.310 |

Compare within a workload. The generator writes one output per index without
reading a data buffer. The map reads and writes a buffer. The sum uses a single
global accumulator. The repeated sum timings include atomic additions to that
accumulator, initialized before warmup, with no per-launch reset. CUDA events
measure the stream interval, including any contention and host submission gaps.
Compilation, allocation and host copies are outside the measured loop.

For the large map the upstream medians ranged from 500.070 to 563.149 µs.
The bounded medians ranged from 500.531 to 562.561 µs. The two paths traded
places across trials. For the generator, bounded medians ranged from 38.835 to
40.013 µs, NVCC from 39.296 to 39.578 µs and LLVM from 39.808 to 40.115 µs.

[Trial 1](L4-maps.json), [trial 2](L4-maps-2.json) and [trial 3](L4-maps-3.json)
contain every sample, source and disassembly hashes, registers and resource usage.
The earlier L4-shared and L4-controls files cover smaller suites. Only the three
L4-maps trials enter the table.

## Reproduce

From the fork root with Lean 4.36 and Python 3.11 or newer, run the following.

```sh
lake build LeanNativeCUDA
lake env lean --run benchmarks/cuda/eval.lean
lake env lean --run benchmarks/cuda/emit.lean ptx-out
python -m pip install llvmlite==0.46.0
python benchmarks/cuda/llvm_ref.py ptx-out/llvm.ptx
```

The interpreter checks the complete heap at 24 reduction launches. Each uses
two blocks, with 32, 64, 96 or 256 threads per block. Include the generated PTX
directory, benchmark script and reference directory on the CUDA host. With
CuPy, NVCC, ptxas and cuobjdump on the path, run

```sh
for run in 1 2 3; do
  python benchmarks/cuda/bench.py ptx-out --samples 31 --batch 40 --report "trial-$run.json" || exit 1
done
python benchmarks/cuda/summarize.py ptx-out trial-*.json
```

Each trial checked 475 cases before timing and 22 exact warmup results at
the timed sizes. For each of 19 lengths, the suite tested three i32 maps, two
i64 maps, four generators with four seeds each and four block widths for sum.
The checks include empty ranges, partial final blocks, wraparound, nonzero
accumulation and untouched memory. Python assertions must be enabled.

Only the L4 was run on hardware. The emitted modules target PTX 8.0, sm_70.
Using ptxas 12.9.86 separately, all 13 Lean fixtures and the LLVM control
assembled for sm_70, sm_75, sm_80, sm_86, sm_89 and sm_90. The deliberately
width-mismatched special-register move failed as expected. For the proof
boundary and translation steps, see [nvdriver verification](../../verification/nvdriver/README.md).
