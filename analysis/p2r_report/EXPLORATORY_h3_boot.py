#!/usr/bin/env python3
"""EXPLORATORY (not preregistered; human decision 2026-12-04 on amendment 5(d)): bootstrap interval for the P2R H3
correlation (Gemma-2-9B vs Mistral-7B-v0.1, Spearman rho of fact-level mean D1, set `correct`).

Point estimate: exactly the frozen computation (analysis/p2/p2_analysis.py: fact means of D1 grouped by
(fact_id, relation) from the long data; Spearman rho over the facts present in both models). The script asserts that it
reproduces `rho` and `n_facts` in results/P2Ranalysis/correct/p2_decision.json.
Interval (method fixed before running): nonparametric bootstrap over the common facts (resampled with replacement),
B = 2000, 95% percentile interval, numpy default_rng(20261121). Raw rho only; the disattenuated value is not
bootstrapped. Licenses nothing; for the appendix, labelled EXPLORATORY.
Usage: EXPLORATORY_h3_boot.py <out.json>"""
import json
import sys
from pathlib import Path

import numpy as np
import pandas as pd
from scipy.stats import spearmanr

ROOT = Path(__file__).resolve().parents[2]
A = ROOT / "results/P2Ranalysis/correct"
X, Y = "google/gemma-2-9b", "mistralai/Mistral-7B-v0.1"
CSV = {X: A / "long_gemma-2-9b_correct.csv", Y: A / "long_Mistral-7B-v0.1_correct.csv"}
B, SEED = 2000, 20261121


def main(out):
    fm = {m: pd.read_csv(p).groupby(["fact_id", "relation"]).D1.mean() for m, p in CSV.items()}
    common = sorted(set(fm[X].dropna().index) & set(fm[Y].dropna().index))
    u, v = fm[X].loc[common].to_numpy(), fm[Y].loc[common].to_numpy()
    rho = float(spearmanr(u, v).statistic)
    dec = json.load(open(A / "p2_decision.json"))["H3"][f"{X} vs {Y}"]
    assert len(common) == dec["n_facts"] and abs(rho - dec["rho"]) < 1e-12, (len(common), rho, dec)
    rng = np.random.default_rng(SEED)
    n = len(common); bs = np.empty(B)
    for b in range(B):
        i = rng.integers(0, n, n)
        bs[b] = spearmanr(u[i], v[i]).statistic
    ok = bs[np.isfinite(bs)]
    res = {"status": "EXPLORATORY", "note": __doc__.split("\n\n")[0], "pair": f"{X} vs {Y}", "n_facts": n, "rho": rho,
           "method": "nonparametric bootstrap over common facts, percentile", "B": B, "seed": SEED,
           "n_finite": int(ok.size), "ci95": [float(np.percentile(ok, 2.5)), float(np.percentile(ok, 97.5))],
           "source": {"long_csv": {m: str(p.relative_to(ROOT)) for m, p in CSV.items()},
                      "decision": str((A / "p2_decision.json").relative_to(ROOT))}}
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    Path(out).write_text(json.dumps(res, indent=1))
    print(json.dumps({k: res[k] for k in ("n_facts", "rho", "ci95", "n_finite")}))


if __name__ == "__main__":
    main(sys.argv[1])
