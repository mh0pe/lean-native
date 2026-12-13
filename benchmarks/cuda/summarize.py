"""Check source hashes and summarize matching GPU trials. Python 3.11+."""
import hashlib
import json
from pathlib import Path
from statistics import median
import sys

ptx = Path(sys.argv[1])
ref = Path(__file__).resolve().parent / "reference"
sources = list(ptx.glob("*.ptx")) + list(ref.glob("*.ptx")) + list(ref.glob("*.cu"))
hashes = {hashlib.sha256(p.read_bytes()).hexdigest() for p in sources}
trials = [json.loads(Path(p).read_text()) for p in sys.argv[2:]]
if not trials:
    sys.exit("Pass a PTX directory followed by the L4-maps JSON reports")
first = trials[0]
for trial in trials:
    for field in ("kernels", "arch", "nvcc", "cupy", "batch"):
        if trial[field] != first[field]:
            sys.exit(f"Inputs differ in {field}")
    if trial["cases"] != 475 or trial["warmup_checks"] != 22:
        sys.exit("Incomplete correctness run")
    if any(k["source"] not in hashes for k in trial["kernels"].values()):
        sys.exit("Missing or mismatched source")
    if set(trial["results"]) != {"1048576", "8388621"}:
        sys.exit("Unexpected benchmark sizes")
    for row in trial["results"].values():
        if set(row) != set(trial["kernels"]) - {"map64_wide", "map64_bounded"}:
            sys.exit("Missing or extra timed kernels")
        for values in row.values():
            if median(values["samples_us"]) != values["median_us"]:
                sys.exit("Reported median does not match recorded timings")
print("words,kernel,regs,median_us,min_trial_us,max_trial_us")
for n, row in first["results"].items():
    for key in row:
        times = [t["results"][n][key]["median_us"] for t in trials]
        print(n, key, first["kernels"][key]["regs"],
              *(f"{stat(times):.3f}" for stat in (median, min, max)), sep=",")
