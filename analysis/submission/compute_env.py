"""EXPLORATORY (submission, descriptive): logged GPU time of every GPU run and the library versions those runs and
the analysis fits recorded. GPU minutes per run = last minus first timestamp in its log.jsonl (same rule as
analysis/g5/g5_expl.py, which gives the paper's per-study minutes). Container start-up and model download are not
in the logs and are not counted. Writes results/submission/compute_env.json."""
import glob, json, pathlib, re
import pandas as pd

ROOT = pathlib.Path(__file__).resolve().parents[2]
runs = {}
for f in sorted(ROOT.glob("results/*/*/log.jsonl")):
    ev = [json.loads(l) for l in f.read_text().splitlines() if l.strip()]
    starts = [e for e in ev if e.get("event") == "start"]
    if not starts or not str(starts[0].get("device", "")).startswith("cuda"):
        continue
    ts = [pd.Timestamp(e["utc"]) for e in ev if "utc" in e]
    runs[f.parent.name] = {"stage": f.parent.parent.name, "model": starts[0].get("model"),
                           "dtype": starts[0].get("dtype"), "minutes": (max(ts) - min(ts)).total_seconds() / 60}


def grp(name):
    s = runs[name]["stage"]
    if s.endswith("smoke"):
        return "smoke"
    if s == "S3b":
        return "study1"
    return "replication" if any(k in name for k in ("gemma-2-9b", "Mistral-7B")) else "study2"


by = {}
for k in runs:
    g = grp(k); by.setdefault(g, {"n_runs": 0, "minutes": 0.0})
    by[g]["n_runs"] += 1; by[g]["minutes"] += runs[k]["minutes"]

libs = {}
for f in list(ROOT.glob("results/P2/*/meta.json")) + list(ROOT.glob("results/S3b/*/meta_shard0.json")):
    for k, v in json.loads(f.read_text()).get("libs", {}).items():
        if v:
            libs.setdefault(k, set()).add(v)
rv = {"R": set(), "lme4": set()}
for f in glob.glob(str(ROOT / "results/**/*.json"), recursive=True):
    t = pathlib.Path(f).read_text(errors="ignore")
    for m in re.finditer(r'"lme4":\s*"([^"]+)"', t):
        rv["lme4"].add(m.group(1))
    for m in re.finditer(r'"R":\s*"R version ([0-9.]+)', t):
        rv["R"].add(m.group(1))

out = {"status": "EXPLORATORY", "rule": "minutes = last - first log timestamp per GPU run",
       "runs": runs, "by_group": by, "total_minutes": sum(r["minutes"] for r in runs.values()),
       "n_gpu_runs": len(runs), "gpu_libs": {k: sorted(v) for k, v in libs.items()},
       "analysis_versions": {k: sorted(v) for k, v in rv.items()}}
p = ROOT / "results/submission/compute_env.json"; p.parent.mkdir(parents=True, exist_ok=True)
p.write_text(json.dumps(out, indent=1) + "\n")
print(json.dumps({k: out[k] for k in ("by_group", "total_minutes", "n_gpu_runs", "gpu_libs", "analysis_versions")}, indent=1))
