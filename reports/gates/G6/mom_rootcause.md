# G6 replicator finding: root cause of the 4 MoM-diff mismatches (Claude, 2026-12-05; not a review)

Sources: `results/P2Rexpl/G6_mom_rootcause.json` (`analysis/p2r_report/G6_mom_rootcause.py`; ledger "EXPLORATORY G6
check: root cause of replicator MoM mismatch (replicator estimator with rank cutoff fixed)"), the replicator's
`mine.json` and scripts (`recompute.py` MoM block, `momprobe2.py`), `paper/numbers.tex`.

## Values
| macro | paper (`numbers.tex`) | replicator "Henderson III" | paper − that | replicator sequential Type I | paper − that | replicator Type I, rank cutoff fixed |
|---|---|---|---|---|---|---|
| prMomDiffDOneGemma | 0.231 (0.2313185366531615) | 0.1979500832 | +0.0334 | 0.2290563919 | +0.0023 | 0.2313185366531618 |
| prMomDiffDFourGemma | 0.082 (0.0820730805805883) | 0.0457486066 | +0.0363 | 0.0851507076 | −0.0031 | 0.0820730805805928 |
| prMomDiffDOneMistral | 0.227 (0.2273872770914413) | 0.1848191422 | +0.0426 | 0.2270342566 | +0.0004 | 0.2273872770914405 |
| prMomDiffDFourMistral | 0.221 (0.2212224406495287) | 0.1970520500 | +0.0242 | 0.2205019153 | +0.0007 | 0.2212224406495288 |

## Where the paper uses them
- Appendix Table `tab:p2rdfour`, row "MoM diff D1 / D4" (moved there by the layout deviation). Nowhere in the main text.
- The P2R decision file uses only their **sign** (H1 needs MoM diff > 0, H1-alt needs < 0). All variants above are
  > 0, and H1/H1-alt are already decided by the REML conditions, so no rule or cell outcome depends on which value
  is right.

## Root cause
1. **Inputs are identical.** The replicator's residualised, carrier-averaged cell means equal the frozen
   `mom_cells` output exactly (max |difference| 0.0; same 1395 / 1225 cells, same keys).
2. **"Sequential Type I" column: the replicator's computation is wrong (numerical).** It is the same estimator as
   the frozen `henderson3` (sequential reductions relation → frame → relation:frame → fact, solved for the
   components). It builds projections as `A @ np.linalg.pinv(A)` with numpy's default cutoff (1e-15 × largest
   singular value). The dummy-coded design is exactly collinear (one zero singular value per added factor), and
   1–3 of those numerical zeros sit above numpy's default cutoff but below the standard rank cutoff
   (max(m, n) × eps × largest), which the frozen code uses. pinv inverts them, so the "projections" are not exact:
   for Gemma their traces are 156.001 and 343.001 instead of the ranks 156 and 343. Rerunning the replicator's own
   code with only that cutoff changed reproduces the paper values to 15 significant digits (last column). The
   error is larger for Gemma because its near-zero singular values are inverted less cleanly.
3. **"Henderson III" column: the replicator used a different estimator.** Its quadratic forms adjust each term
   for all the others (relation after frame; frame after relation and fact; relation:frame and fact after all
   others). The preregistered estimator is the sequential one: the P2 prereg (section 4, "Henderson-III
   method-of-moments sensitivity (`analysis/p2/p2_mom.py` …)") points to the frozen file, whose docstring fixes
   "Random terms fitted sequentially: relation, frame, relation:frame (rt), fact". The replicator did not read
   the code, by design, and correctly noted that the prereg *text* does not name the quadratic forms. Both are
   Henderson-III-type estimators, but only the sequential one is preregistered. That variant also used the same
   pinv cutoff.

## Verdict
The paper values are the preregistered estimator, computed correctly. The replicator's Type-I numbers have a
rank-tolerance error, and its "Henderson III" numbers use a different, non-preregistered set of quadratic forms.
One weakness is on the prereg side: its text defines the estimator only by pointing to the code. The appendix
could add "(sequential: relation, frame, relation × frame, fact)" next to "MoM"; this is not done.
