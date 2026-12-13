"""Compare emitted PTX, archived map and the nvdriver CUDA C++ baseline on one device."""
import argparse, hashlib, json, random, statistics, subprocess
from pathlib import Path
import numpy as np
import cupy as cp

here = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument("ptx", type=Path)
parser.add_argument("--report", type=Path, default=Path("cuda-report.json"))
parser.add_argument("--check-only", action="store_true", help="run correctness cases and skip timing")
parser.add_argument("--samples", type=int, default=17)
parser.add_argument("--batch", type=int, default=40)
opt = parser.parse_args()
assert opt.samples > 0 and opt.batch > 0

def run(*args):
    return subprocess.check_output(list(map(str, args)), text=True, stderr=subprocess.STDOUT)

def gpu():
    return run("nvidia-smi", "--query-gpu=name,driver_version,utilization.gpu,memory.used",
               "--format=csv,noheader").strip()

def sha(data):
    return hashlib.sha256(data).hexdigest()

def compile_kernel(key, path, name):
    cubin = opt.ptx / (key + ".cubin")
    if path.suffix == ".cu":
        run("nvcc", "-O3", "-arch=" + arch, "-cubin", path, "-o", cubin)
    else:
        run("ptxas", "-O3", "-arch=" + arch, path, "-o", cubin)
    module = cp.RawModule(path=str(cubin.resolve()))
    modules.append(module)
    kernel = module.get_function(name)
    sass = run("cuobjdump", "-sass", cubin)
    # Compare code bytes without ELF/debug metadata or filename headers.
    code = run("cuobjdump", "-elf", cubin)
    (opt.ptx / (key + ".sass")).write_text(sass)
    (opt.ptx / (key + ".elf.txt")).write_text(code)
    report["kernels"][key] = dict(source=sha(path.read_bytes()),
        sass=sha(sass[sass.index("Function :"):].encode()), regs=kernel.num_regs,
        shared=kernel.shared_size_bytes, local=kernel.local_size_bytes)
    return kernel

def launch(k, threads, n, args):
    blocks = max(1,(n+threads-1)//threads)
    if blocks*threads > 2**32:
        raise ValueError("padded grid exceeds the 32-bit reference domain")
    k((blocks,), (threads,), args)

def check():
    cases = 0
    for n in [0,1,2,31,32,33,63,64,65,95,96,97,255,256,257,1023,1024,1025,1048589]:
        size = n + 1024
        x = rng.integers(0, 1<<32, size, dtype=np.uint32)
        a = cp.asarray(x)
        for key in ("old", "wide", "map32"):
            y = cp.asarray(np.full(size, sentinel, dtype=np.uint32))
            launch(kernels[key],256,n,(a,y,np.uint64(n)))
            expected = np.full(size, sentinel, dtype=np.uint32)
            expected[:n] = x[:n] + x[:n]
            np.testing.assert_array_equal(y.get(),expected)
            cases += 1
        np.testing.assert_array_equal(a.get(),x)
        x64 = rng.integers(0, 1<<64, size, dtype=np.uint64)
        a64 = cp.asarray(x64)
        t = x64 + x64
        u = t - x64
        expected64 = np.full(size, sentinel, dtype=np.uint64)
        expected64[:n] = ((((u*t) & x64) | u) ^ t)[:n]
        for key in ("map64_wide","map64_bounded"):
            y64 = cp.asarray(np.full(size, sentinel, dtype=np.uint64))
            launch(kernels[key],256,n,(a64,y64,np.uint64(n)))
            np.testing.assert_array_equal(y64.get(), expected64)
            np.testing.assert_array_equal(a64.get(), x64)
            cases += 1
        for key in ("nvcc","llvm","indexed","bounded"):
            for seed in (0, 317735713, 3630928240, 0xffffffff):
                y = cp.asarray(np.full(size, sentinel, dtype=np.uint32))
                launch(kernels[key],64,n,(y,np.uint32(seed),np.uint32(n)))
                expected = np.full(size,sentinel,dtype=np.uint32)
                expected[:n] = np.uint32(seed) ^ (np.arange(n,dtype=np.uint32)*np.uint32(0x9e3779b9))
                np.testing.assert_array_equal(y.get(),expected)
                cases += 1
        for threads in widths:
            y = cp.asarray(np.array([sentinel,123,sentinel],dtype=np.uint32))
            launch(kernels[str(threads)],threads,n,(a,y[1:],np.uint64(n)))
            expected = (int(x[:n].sum(dtype=np.uint64))+123) % (1<<32)
            np.testing.assert_array_equal(y.get(),[sentinel,expected,sentinel])
            cases += 1
        np.testing.assert_array_equal(a.get(),x)
    return cases

def time_group(n, keys):
    a = cp.asarray(rng.integers(0,1<<32,n,dtype=np.uint32))
    y = cp.empty_like(a)
    z = cp.asarray(np.zeros(1,dtype=np.uint32))
    tasks = {}
    for key in keys:
        threads = int(key) if key.isnumeric() else 256
        args = ((y,np.uint32(317735713),np.uint32(n)) if key in ("indexed","bounded","nvcc","llvm")
                else (a,z if key.isnumeric() else y,np.uint64(n)))
        tasks[key] = (kernels[key],threads,n,args)
        if key.isnumeric():
            z.fill(0)
        else:
            y.fill(sentinel)
        for _ in range(5):
            launch(*tasks[key])
        # Exercise the exact timed argument pack at the actual grid size.
        if key.isnumeric():
            expected = (5 * int(a.sum(dtype=cp.uint64))) % (1 << 32)
            np.testing.assert_array_equal(z.get(), [expected])
        elif key in ("old", "wide", "map32"):
            np.testing.assert_array_equal(y.get(), (a + a).get())
        else:
            expected = np.uint32(317735713) ^ (np.arange(n, dtype=np.uint32) * np.uint32(0x9e3779b9))
            np.testing.assert_array_equal(y.get(), expected)
        report["warmup_checks"] += 1
    cp.cuda.get_current_stream().synchronize()
    timers = {k:[] for k in keys}
    events = [cp.cuda.Event() for _ in range(2)]
    for _ in range(opt.samples):
        order = list(keys)
        randomizer.shuffle(order)
        for key in order:
            events[0].record()
            for _ in range(opt.batch):
                launch(*tasks[key])
            events[1].record()
            events[1].synchronize()
            timers[key].append(cp.cuda.get_elapsed_time(*events)*1000/opt.batch)
    return {k:dict(median_us=statistics.median(t), samples_us=t) for k,t in timers.items()}

before=gpu()
arch = "sm_" + cp.cuda.Device().compute_capability
assert arch in ["sm_70","sm_75","sm_80","sm_86","sm_89","sm_90"]
report=dict(before=before, arch=arch, nvcc=run("nvcc","--version").splitlines()[-1],
            cupy=cp.__version__, batch=opt.batch, warmup_checks=0, kernels={}, results={})
widths = [32,96,256,1024]
modules = []
rng = np.random.default_rng(1213)
randomizer = random.Random(1213)
sentinel = 0xaaaaaaaa
kernels = { "old": compile_kernel("old",here/"reference/map_double.ptx","map_double"),
            "wide": compile_kernel("wide",opt.ptx/"map_double.ptx","map_double"),
            "map32": compile_kernel("map32",opt.ptx/"map_double_bounded.ptx","map_double"),
            "map64_wide": compile_kernel("map64_wide",opt.ptx/"map_allops_i64.ptx","map_allops_i64"),
            "map64_bounded": compile_kernel("map64_bounded",opt.ptx/"map_allops_i64_bounded.ptx","map_allops_i64"),
            "nvcc": compile_kernel("nvcc",here/"reference/native_hello.cu","native_hello"),
            "llvm": compile_kernel("llvm",opt.ptx/"llvm.ptx","native_hello"),
            "bounded": compile_kernel("bounded",opt.ptx/"native_hello_bounded.ptx","native_hello"),
            "indexed": compile_kernel("indexed",opt.ptx/"native_hello.ptx","native_hello") }
for t in widths:
    kernels[str(t)]=compile_kernel(str(t),opt.ptx/f"sum_u32_{t}.ptx",f"sum_u32_{t}")
report["cases"]=check()
if opt.check_only:
    print("passed", report["cases"], before, flush=True)
    raise SystemExit(0)
report["before_timing"]=gpu()
for n in (1048576,8388621):
    report["results"][n] = {}
    for group in (["old","wide","map32"],["nvcc","llvm","indexed","bounded"],list(map(str,widths))):
        report["results"][n].update(time_group(n,group))
report["after"]=gpu()
opt.report.write_text(json.dumps(report,indent=2)+"\n")
print("passed",report["cases"],before,report["before_timing"],report["after"])
print("identical map SASS",report["kernels"]["old"]["sass"]==report["kernels"]["wide"]["sass"])
for n, row in report["results"].items():
    print(n, {k:round(v["median_us"],3) for k,v in row.items()})
