"""Stream Charon JSON. Counts include generated and constant initializer functions."""
import collections
import hashlib
import json
import sys
from pathlib import Path

import ijson

def census(path):
    counts = collections.Counter()
    local = False
    with path.open("rb") as src:
        digest = hashlib.file_digest(src, "sha256").hexdigest()
        src.seek(0)
        for key, event, v in ijson.parse(src):
            if key == "has_errors":
                assert v is False
            if key == "translated.fun_decls.item" and event == "start_map":
                local = False
            elif key == "translated.fun_decls.item.item_meta.is_local":
                local = v
                counts["local" if local else "external"] += 1
            elif local and key == "translated.fun_decls.item.body" and event in ("map_key", "string"):
                counts[v] += 1
    assert counts["local"] == sum(v for k, v in counts.items() if k not in ("local", "external"))
    return dict(sha256=digest, bytes=path.stat().st_size, function_declarations=counts)

if __name__ == "__main__":
    print(json.dumps({p.name: census(p) for p in map(Path, sys.argv[1:])}, indent=2))
