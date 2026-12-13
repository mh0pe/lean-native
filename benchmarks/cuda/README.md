# CUDA lowering on a Colab L4

The bounded kernel generated the same 32-bit words as the pinned nvdriver workload.
It used eight registers per thread, matching the NVCC and LLVM controls. The bounded
map used ten, down from twelve in the upstream map. The default wide map used
fourteen. Its shorter PTX sequence did not deliver a consistent throughput gain.

## Results

Each table reports the median of three trial medians in microseconds per launch.
Each trial used 31 randomized samples of 40 consecutive launches per kernel per
size, with five warmup launches. All trials used a Colab NVIDIA L4, driver
580.82.07, CUDA 13.0 and CuPy 14.0.1.

### Repeats starting on an idle GPU

The GPU reported 0% utilization and 0 MiB used before each trial. Immediately
before timing, utilization was 4 to 6% with 244 MiB allocated. This improves
comparability without establishing exclusive use.

| Workload | Path | Registers | 1,048,576 words | 8,388,621 words |
|---|---|---:|---:|---:|
| Double input | Upstream map | 12 | 6.502 | 259.226 |
| Double input | New wide index | 14 | 6.477 | 259.174 |
| Double input | Checked 32-bit index | 10 | 6.221 | 258.739 |
| Generate output | NVCC | 8 | 6.298 | 48.717 |
| Generate output | LLVM NVPTX | 8 | 6.298 | 48.819 |
| Generate output | LeanNative wide | 10 | 6.274 | 56.730 |
| Generate output | LeanNative bounded | 8 | 6.221 | 48.717 |
| Sum input | 32 threads | 12 | 24.090 | 180.403 |
| Sum input | 96 threads | 13 | 10.624 | 66.893 |
| Sum input | 256 threads | 13 | 9.651 | 65.331 |
| Sum input | 1,024 threads | 13 | 14.413 | 104.499 |

[Repeat 1](L4-repeat-1.json), [repeat 2](L4-repeat-2.json) and
[repeat 3](L4-repeat-3.json) contain the raw results. At the larger size the
bounded generator used 14.1% less time than the new wide generator. Upstream
had no equivalent output-only generator. The comparable upstream map and
bounded map differed by less than 0.2% at that size. The 256-thread sum had
the lowest median at both sizes in this set.

### Earlier trials with competing work

All three reported 100% utilization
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
L4-maps trials enter the shared table.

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

## Instrumented execution

[Compute Sanitizer results](L4-sanitizer.txt) record all 475 checks passing
in each of three instruments. Memcheck and synccheck reported zero errors.
Racecheck reported zero hazards and zero warnings. These checks exercise
specific launches and complement the narrower algebraic proofs. Reproduce with

```sh
for tool in memcheck synccheck racecheck; do
  compute-sanitizer --tool "$tool" --target-processes all --error-exitcode 73 \
    "$(python -c 'import sys; print(sys.executable)')" benchmarks/cuda/bench.py ptx-out --check-only || exit 1
done
```
