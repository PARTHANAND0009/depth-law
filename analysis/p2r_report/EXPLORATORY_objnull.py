#!/usr/bin/env python3
"""EXPLORATORY (not preregistered; human GO 2026-12-04): driver for the object-controlled fact-share test of one P2R
model (set `correct`, D1). See analysis/p2r_report/EXPLORATORY_objnull.R and results/P2Rexpl/INTERPRETATION.md.
1. Reads the gating input results/P2Ranalysis/correct/long_<model>_correct.csv unchanged.
2. Adds `object` (materials/facts_v1.jsonl) and `oft`, the answer's first token id. The tokenizer call is the same as
   the frozen n_answer_tokens (analysis/p2/p2_analysis.py line 333):
   AutoTokenizer.from_pretrained(model, local_files_only=True).encode(" " + object, add_special_tokens=False)[0].
3. Writes <outdir>/aug_<short>.csv and runs the R script.
Usage: EXPLORATORY_objnull.py <hf model id> <outdir> [n_boot n_null]"""
import json
import subprocess
import sys
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[2]


def main(model, outdir, nb="1000", nn="1000"):
    short = model.split("/")[1]
    out = ROOT / outdir; out.mkdir(parents=True, exist_ok=True)
    d = pd.read_csv(ROOT / f"results/P2Ranalysis/correct/long_{short}_correct.csv")
    facts = {f["fact_id"]: f["object"] for f in map(json.loads, open(ROOT / "materials/facts_v1.jsonl"))}
    from transformers import AutoTokenizer
    tok = AutoTokenizer.from_pretrained(model, local_files_only=True)
    oft = {o: tok.encode(" " + o, add_special_tokens=False)[0] for o in set(facts.values())}
    d["object"] = d.fact_id.map(facts); d["oft"] = d.object.map(oft)
    assert d.object.notna().all() and d.oft.notna().all()
    tag = f"{short}_n{nb}_{nn}"
    csv = out / f"aug_{tag}.csv"; d.to_csv(csv, index=False)
    js = out / f"EXPLORATORY_objnull_{tag}.json"
    r = subprocess.run(["Rscript", str(ROOT / "analysis/p2r_report/EXPLORATORY_objnull.R"), str(csv), str(js),
                        f"n_boot={nb}", f"n_null={nn}", "seed=20261121", "cores=3", "nc=3"], cwd=ROOT)
    if r.returncode:
        raise SystemExit(f"R failed with exit {r.returncode}")
    res = json.loads(js.read_text()); res["model"] = model; res["tokenizer"] = getattr(tok, "name_or_path", model)
    res["source_csv"] = f"results/P2Ranalysis/correct/long_{short}_correct.csv"
    js.write_text(json.dumps(res, indent=1))
    print(json.dumps({k: res[k] for k in ("model", "status", "point", "seconds")}))
    print("ci", res["boot"]["ci"]["fact_share"], "null p", res["null"]["p"])


if __name__ == "__main__":
    main(*sys.argv[1:])
