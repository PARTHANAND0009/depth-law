import json, sys, math
a, b = json.load(open(sys.argv[1])), json.load(open(sys.argv[2]))
diffs = []
def walk(x, y, p):
    if isinstance(x, dict) and isinstance(y, dict):
        for k in sorted(set(x) | set(y)):
            if k not in x or k not in y:
                diffs.append((p + "/" + k, "missing in " + ("A" if k not in x else "B"))); continue
            walk(x[k], y[k], p + "/" + k)
    elif isinstance(x, list) and isinstance(y, list):
        if len(x) != len(y): diffs.append((p, f"len {len(x)} vs {len(y)}")); return
        for i, (u, v) in enumerate(zip(x, y)): walk(u, v, f"{p}[{i}]")
    elif x != y:
        if isinstance(x, float) and isinstance(y, float):
            diffs.append((p, f"num {x!r} vs {y!r} rel {abs(x-y)/max(abs(x),abs(y),1e-300):.2e}"))
        else:
            diffs.append((p, f"{str(x)[:90]!r} vs {str(y)[:90]!r}"))
walk(a, b, "")
print(len(diffs), "differences")
print("non-mom paths:", [d[0] for d in diffs if "mom" not in d[0]]); import re; print("max rel:", max([float(re.search(r"rel (\S+)", d[1]).group(1)) for d in diffs if "rel" in d[1]] or [0]))
nums = [d for d in diffs if d[1].startswith("num")]
print("numeric differences:", len(nums))
