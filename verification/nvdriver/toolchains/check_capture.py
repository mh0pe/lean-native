"""Check the extended capture, including both references to the method table."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import struct
import sys

HERE = Path(__file__).resolve().parent
nv, directory = map(Path, sys.argv[1:3])
if sys.argv[3:] not in ([], ["--channel"]):
    raise SystemExit("usage: check_capture.py NVDRIVER MIR_DIR [--channel]")
channel = bool(sys.argv[3:])
artifact = "channel/Channel.lean.gz" if channel else "Extended.lean.gz"
text = (directory / "Captured.lean").read_bytes()
if text != gzip.decompress((HERE / artifact).read_bytes()):
    raise ValueError("capture differs from the pinned Lean artifact")
text = text.decode()
capture = json.loads((directory / "capture.json").read_bytes())
roots = [
    "channels::GpEntry::to_le_bytes", "compute::gv100::field",
    "compute::gv100::write_pushbuffer", "compute::gv100::expected_output",
    "rmapi::control_lookup::bucket", "rmapi::control_lookup::index_by_id",
]
if channel:
    roots = ["le::idx::" + prefix + word for prefix in ("", "put_")
             for word in ("u16", "u32", "u64")] + ["channels::GpEntry::encode"] + roots
    if text.count("CoreCallOp.optionOkOr ") != 1:
        raise ValueError("expected exactly one checked ok_or")
if [(x["path"], x["body_index"]) for x in capture["selected"]] != list(zip(roots, range(len(roots)))):
    raise ValueError("unexpected roots")
if capture["unsupported"] or len(capture["source_files"]) != 434:
    raise ValueError("unexpected coverage")
program = capture["program"]
if [x["identity"] for x in program["bodies"]] != [
    "rust-path-v1::" + path for path in roots + ["channels::method_header"]
]:
    raise ValueError("unexpected reachable bodies")

# Compare each of the six fields independently, in order, to the original
# literal constructor calls. This also checks the pinned rustc layout.
source = (nv / "src/nvidia/src/rmapi/control_table.rs").read_bytes()
if hashlib.sha256(source).hexdigest() != "e94a6bf6895732df69010e119ef2e6859305d63b1aadda59fea59dea3afd5624":
    raise ValueError("unexpected driver revision")
rows = source.decode().split("pub static METHODS: [ControlMethod; 2107] = [", 1)[1].split("];", 1)[0]
raw = b"".join(struct.pack("<6I", *(int(x, 0) for x in row.split(",")))
               for row in re.findall(r"m\(([^()]+)\)", rows))
if len(raw) != 2107 * 24:
    raise ValueError("unexpected method count")


def tables(obj):
    if isinstance(obj, list):
        for item in obj:
            yield from tables(item)
    elif isinstance(obj, dict):
        if len(obj.get("bytes", [])) == len(raw):
            yield bytes(entry["byte"] for entry in obj["bytes"] if entry["kind"] == "init")
        else:
            for value in obj.values():
                yield from tables(value)


if list(tables(program)) != [raw, raw]:
    raise ValueError("MIR and Rust table bytes differ")
# Reassemble the ordered leaves and append nodes emitted by the patched writer.
defs = {}
for name, rhs in re.findall(r"(?ms)^def (rodata_\d+) : _root_\.List Trusted\.MirAst\.RodataByte :=\n(.*?)\n\n", text):
    refs = re.findall(r"rodata_\d+", rhs)
    data = bytes(int(b) for b in re.findall(r"RodataByte\.init (\d+)", rhs))
    if ("uninit" in rhs or bool(refs) == bool(data) or len(data) > 128 or name in defs):
        raise ValueError("unexpected rodata shape")
    defs[name] = b"".join(defs[k] for k in refs) if refs else data
uses = re.findall(r"ConstLit\.rodataRef (rodata_\d+) 2 0 none", text)
if [defs[x] for x in uses] != [raw, raw]:
    raise ValueError("Lean table bytes differ")
small = (HERE.parent / "anneal/Captured.lean").read_text()
idx = roots.index("compute::gv100::expected_output")
if small.split("def body_0 :")[1].split("def program")[0].strip() != (
        text.split(f"def body_{idx} :")[1].split(f"def body_{idx + 1}")[0].strip()):
    raise ValueError("the oracle body changed")
print(f"{len(roots)} roots, {len(program['bodies'])} bodies, {len(defs)} read-only definitions, two matched {len(raw)}-byte tables.")
print("Table SHA-256", hashlib.sha256(raw).hexdigest())
