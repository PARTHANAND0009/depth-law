"""G6 check (human request 2026-12-05): root cause of the replicator's prMomDiff* mismatch.
Crosses inputs and estimators: (frozen cells | replicator cells) x (frozen henderson3 | replicator's sequential
Type-I solve, re-implemented verbatim from its momprobe scripts). Also reports matrix ranks under each rank rule.
Changes nothing in the analysis; writes results/P2Rexpl/G6_mom_rootcause.json."""
import json, pathlib, sys
import numpy as np, pandas as pd
ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "analysis/p2"))
import p2_analysis as A  # noqa: E402
import p2_mom as M  # noqa: E402

COV = ["n_answer_tokens", "n_subject_tokens", "log_cooc_proxy", "answer_prior"]


def rep_cells(d, y):  # replicator momprobe2 'rows_cov_carrier', verbatim logic
    d = d[d[y].notna()].copy()
    X = [np.ones(len(d))] + [d[c].to_numpy(float) for c in COV] + [(d.carrier == l).to_numpy(float) for l in sorted(d.carrier.unique())[1:]]
    X = np.column_stack(X); b, *_ = np.linalg.lstsq(X, d[y].to_numpy(float), rcond=None); d["y_"] = d[y] - X @ b
    return d.groupby(["fact_id", "relation", "frame"], as_index=False).y_.mean().rename(columns={"fact_id": "fact", "y_": "y"})


def Z(cm, cols):
    key = cm[cols].astype(str).agg("|".join, axis=1); u = {k: i for i, k in enumerate(sorted(key.unique()))}
    z = np.zeros((len(cm), len(u))); z[np.arange(len(cm)), key.map(u).to_numpy()] = 1; return z


def rep_est(cm, rcond=None):  # replicator's sequential Type-I solve (pinv projections), verbatim logic
    n = len(cm); yv = cm.y.to_numpy(float); one = np.ones((n, 1))
    C = {"relation": Z(cm, ["relation"]), "frame": Z(cm, ["frame"]), "rt": Z(cm, ["relation", "frame"]), "fact": Z(cm, ["fact"])}
    H = (lambda a: a @ np.linalg.pinv(a)) if rcond is None else (lambda a: a @ np.linalg.pinv(a, rcond=max(a.shape) * np.finfo(float).eps))
    seq = ["relation", "frame", "rt", "fact"]; Hp = one @ one.T / n; F = {}; cols = [one]
    for k in seq:
        cols.append(C[k]); Hn = H(np.column_stack(cols)); F[k] = Hn - Hp; Hp = Hn
    F["residual"] = np.eye(n) - Hp
    names = seq + ["residual"]; Am = np.zeros((5, 5)); q = np.zeros(5)
    for i, k in enumerate(names):
        P = F[k]; q[i] = yv @ P @ yv
        for j, c in enumerate(names):
            Am[i, j] = np.trace(P) if c == "residual" else np.sum((P @ C[c]) * C[c])
    s = dict(zip(names, np.linalg.solve(Am, q)))
    den = s["fact"] + s["rt"] + s["frame"] + s["residual"]
    return {"raw": s, "diff": (s["rt"] + s["frame"] + s["residual"] - s["fact"]) / den,
            "ranks_pinv": [int(np.linalg.matrix_rank(np.column_stack([one] + [C[k] for k in seq[:i]]))) for i in range(5)]}


def frozen_ranks(cm):
    d, Zs = M.design(cm); X = np.ones((len(d), 1)); r = [M.orth(X).shape[1]]
    for t in M.TERMS:
        X = np.hstack([X, Zs[t]]); r.append(M.orth(X).shape[1])
    return r


out = {}
for short in ("gemma-2-9b", "Mistral-7B-v0.1"):
    D = pd.read_csv(ROOT / f"results/P2Ranalysis/correct/long_{short}_correct.csv")
    for y in ("D1", "D4"):
        fc = A.mom_cells(D, y, A.COV).sort_values(["fact", "frame"]).reset_index(drop=True)
        rc = rep_cells(D, y).sort_values(["fact", "frame"]).reset_index(drop=True)
        same_keys = bool((fc[["fact", "relation", "frame"]].values == rc[["fact", "relation", "frame"]].values).all())
        r = {"n_cells": len(fc), "cells_identical_keys": same_keys,
             "cells_max_abs_diff": float(np.abs(fc.y.to_numpy() - rc.y.to_numpy()).max()),
             "frozen_est_on_frozen_cells": M.henderson3(fc)["diff"],
             "frozen_est_on_rep_cells": M.henderson3(rc)["diff"],
             "rep_est_on_frozen_cells": rep_est(fc)["diff"],
             "rep_est_on_rep_cells": rep_est(rc)["diff"],
             "frozen_raw": M.henderson3(fc)["raw"], "rep_raw_on_frozen_cells": rep_est(fc)["raw"],
             "ranks_frozen_svd_rule": frozen_ranks(fc), "ranks_numpy_matrix_rank": rep_est(fc)["ranks_pinv"]}
        # projection traces as each estimator builds them, and singular values between the two cutoffs
        n = len(fc); one = np.ones((n, 1))
        Cs = [Z(fc, ["relation"]), Z(fc, ["frame"]), Z(fc, ["relation", "frame"]), Z(fc, ["fact"])]
        tr_pinv, gap = [], []
        for i in range(1, 5):
            Xc = np.column_stack([one] + Cs[:i]); s = np.linalg.svd(Xc, compute_uv=False)
            tr_pinv.append(float(np.trace(Xc @ np.linalg.pinv(Xc))))
            lo, hi = s.max() * 1e-15, s.max() * max(Xc.shape) * np.finfo(float).eps
            gap.append(int(((s > lo) & (s <= hi)).sum()))
        r["trace_pinv_projection"] = tr_pinv
        r["n_singular_values_kept_by_pinv_but_dropped_by_frozen_rule"] = gap
        r["numpy_version"] = np.__version__
        r["rep_est_on_frozen_cells_pinv_cutoff_fixed"] = rep_est(fc, rcond="fixed")["diff"]
        out[f"{short} {y}"] = r
        print(short, y, {k: v for k, v in r.items() if "raw" not in k})
(ROOT / "results/P2Rexpl/G6_mom_rootcause.json").write_text(json.dumps(out, indent=1, default=float) + "\n")
