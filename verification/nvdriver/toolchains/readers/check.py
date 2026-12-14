"""Fail if the proof and pinned Aeneas reader bodies diverge."""
from pathlib import Path
import hashlib
import sys

d = Path(__file__).resolve().parent
raw = (d / "Get.lean").read_bytes()
if hashlib.sha256(raw).hexdigest() != "26465a014588c8e83fa1888a7d0cb4ac9f7720a9ccdab6b4b827af0bad8ae328":
    raise SystemExit("review the new reader export and its external operations")
if len(sys.argv) > 1 and Path(sys.argv[1]).read_bytes() != raw:
    raise SystemExit("fresh Aeneas export differs from Get.lean")
s = raw.decode()
start = s.index("def le.get.array")
end = s.index("end nv_rs_core", start)
local = s[start:end]
if local.count("#usize") != 3 or local.count("def le.get.") != 4:
    raise SystemExit("unexpected literal or declaration count")
model = (d / "GetChecked.lean").read_text()
prefix, rest = model.split("-- BEGIN EXTRACT\n")
code, proofs = rest.split("-- END EXTRACT")
if code != local.replace("#usize", ""):
    raise SystemExit("local reader bodies changed during linking")
for word in ("sorry", "admit", "axiom", "native_decide"):
    if word in model.split():
        raise SystemExit("unexpected proof dependency: " + word)
print("Four extracted reader definitions matched after normalizing three usize literals.")
