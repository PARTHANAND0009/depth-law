"""G6 reproduction check (answers replicator finding on prMomDiff*): recompute the P2R MoM diff by calling the
FROZEN P2 code (analysis/p2/p2_analysis.py mom(), analysis/p2/p2_mom.py henderson3) on the gating long CSVs, and
compare with results/P2Ranalysis/correct/p2_results.json. Changes nothing; prints and writes one JSON."""
import json, pathlib, sys
import pandas as pd
ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "analysis/p2"))
import p2_analysis as A  # noqa: E402

out = {}
res = json.loads((ROOT / "results/P2Ranalysis/correct/p2_results.json").read_text())
for short, model in (("gemma-2-9b", "gemma-2-9b"), ("Mistral-7B-v0.1", "Mistral-7B-v0.1")):
    D = pd.read_csv(ROOT / f"results/P2Ranalysis/correct/long_{short}_correct.csv")
    for y in ("D1", "D4"):
        m = A.mom(D, y, A.COV)
        stored = None
        for k, v in res["models"].items():
            if short.lower() in k.lower():
                stored = v.get("mom", {}).get(y, {}).get("diff")
        out[f"{short} {y}"] = {"recomputed_diff": m.get("diff"), "stored_diff": stored}
        print(short, y, "recomputed", m.get("diff"), "stored", stored)
(ROOT / "results/P2Rexpl/G6_mom_repro.json").write_text(json.dumps(out, indent=1) + "\n")
