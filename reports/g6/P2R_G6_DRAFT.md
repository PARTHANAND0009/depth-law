# G6 draft: P2R paper edits (NOT applied; awaiting GO G6)

The edits are in a scratch worktree, not in `paper/` or `scripts/`. This folder holds them as diffs against 769d71e:
`main.tex.P2R.diff`, `appendix.tex.P2R.diff`, `make_numbers.py.P2R.diff`, `make_tables.py.P2R.diff`, and the
compiled draft `main_P2R_DRAFT_preview.pdf` (16 pages; no undefined macros; `check_numbers` ok on the draft).

## Blocking: installs not yet on origin
origin/master (769d71e) has no `prereg/deviations/D-P2R-20261204-analysis-env.md`. The message "installed at `<sha>`"
had a placeholder sha. Install order (each script refuses if the previous one is missing):
1. `reports/pending_frozen_changes/P2R/APPLY_P2R_analysis_env.sh`
2. `reports/pending_frozen_changes/P2R/APPLY_P2R_S_caveat.sh`
3. `reports/pending_frozen_changes/P2R/APPLY_P2R_exploratory_additions.sh` (new)
4. after GO G6: Claude commits the edits below and runs `make_numbers.py` / `make_tables.py` through the ledger
5. `reports/pending_frozen_changes/P2R_G6/APPLY_P2R_required_macros.sh` (new; needs step 4)
6. Claude reruns `scripts/integrity_summary.py` (deviation count, ledger counts) and `make_numbers.py`

## Edits by location (amendment 5(c))
| location | edit | covered by |
|---|---|---|
| L1 abstract | decision-study sentence removed; S with caveat appended (197 words) | 5(c) + D-P2R-20261204-S-caveat |
| L1 abstract | no exploratory clause (only 3 words of room; options A–C in the deviation record) | — |
| L2 contributions | Lg appended to bullet 2 | 5(c) |
| L3 §P2 | `tab:p2r` per-model table (fixed caption; rule rows; H3 row); `tab:p2rtally` four-family tally (fixed caption) | 5(c) |
| L3 §P2 | paragraph "Preregistered replication.": Lg; tally intro sentence; section 6 \expl refit sentence | 5(c), s6 |
| L3 §P2 | object-controlled sentence, pre-fixed INTERPRETATION.md wording with macros, null $p\le$ floor | D-P2R-20261205-exploratory-additions row 1 |
| L3 §P2 | answer-identity shares both models; "in Mistral answer identity is the larger component, above the remaining fact share (point estimates)" | same, row 2 |
| L4, L5 | Lg | 5(c) |
| (i)–(iv) | fixed edits: "in \llama{} and \olmo{}"; nine-billion sentence; (iii) caption + practice sentence; (iv) two edits | 5(c) |
| Limitations | the fixed replication sentence | 5(c) |
| Appendix | new section "Preregistered replication: sensitivities" (`generated/prsens`, `tab:prsens`) | 5(d) non-gating |
| Appendix | \expl agreement-interval paragraph (H3 $\rho$, bootstrap over facts) | exploratory-additions row 3 |
| Appendix | Deviations list: analysis env, abstract wording, exploratory additions | exploratory-additions row 4 |

## make_numbers.py / make_tables.py
- make_numbers: one P2R block before `# ---- write`; 294 new macros (1149 total), no new MISSING. Families: `pr*`
  (status, inclusion, D1/D4 estimates with CIs, rules, replication, tally, cell, H3, sensitivities, LOFO);
  `explPr*` (EXPLORATORY: section 6 object refit, H3 interval, object-controlled test `explPrOc*`).
- make_tables: `prsens.tex` block.
- Required macros (frozen list): 149 preregistered `pr*` names (`P2R_G6/P2R_required_block.py.txt`); all exist in
  the draft numbers.tex (checked). `explPr*` are not required.

## Open issue: page limit
The body runs about 20 lines onto page 9 (ACL long: 8). Options, all human decisions:
(a) trim non-P2R text (formatting outside L1–L5 goes through G6); (b) merge the rule rows of `tab:p2r`;
(c) move the D4/MoM rows of `tab:p2r` to the appendix. Not applied.

## After GO G6 (Claude)
Apply the diffs to `paper/` and `scripts/`, run make_numbers/make_tables/check_numbers via `scripts/log_run.py`,
compile, commit, push; then the human runs step 5; then fresh-context claim-auditor and citation-verifier at G6.
