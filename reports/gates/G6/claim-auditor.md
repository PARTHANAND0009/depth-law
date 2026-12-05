G6 claim audit, commit 7307b43. Scope: paper/main.tex, paper/appendix.tex, paper/generated/*.tex, and the diff 769d71e..7307b43.

## 0. check_numbers.py (not run by me)
My Bash call was blocked by the hook `.claude/hooks/protect_frozen.py`. Any command that names `scripts/check_numbers.py` is blocked, so I could not run it.

Substitute evidence from the ledger:
- The last ledger entry for check_numbers is "P2 sensitivity table moved to appendix", utc 2026-12-05T07:08:01, exit_code 0.
- Its input hashes match the current files:
  - numbers.tex: fa8246eb...7847fd
  - main.tex: f8edf8ba...2f9dd3a7a
  - appendix.tex: c64b4456...29daf97e1
- I checked this with `shasum -a 256`. Those are the committed files at 7307b43, so the check covers the final text.

## 1. What I verified
- **S, Lg and the tally:** The abstract S, Lg at L2, L3, L4 and L5, the tally sentence and the tally table captions match 5(c) R1. The only differences are the S-caveat words "which includes answer-token identity". D-P2R-20261204-S-caveat covers that, and it is installed.
- **Placement:** S is the last sentence of the abstract. The old decision-study sentence is removed from the abstract. It stays in contribution 3.
- **Fixed edits (i)-(iv):** All four are applied as written. The Limitations sentences also match (ii) and the "adds two families" sentence.
- **L3 order:** Table, Lg, tally sentence, section 6 refit, then the exploratory sentences, as 5(c) requires.
- **No other-rule sentences:** None of the other rules passes in both models (H1, H1-alt and the four rules are all "not shown" in `p2_decision.json`), so adding none is correct.
- **Numbers vs source files:**
  - The replication table values match `results/P2Ranalysis/correct/p2_decision.json`.
  - The object-controlled values (fact share and interval, answer-identity share and interval, null p) match `results/P2Rexpl/EXPLORATORY_objnull/*.json`.
  - Null p is 1/1001, shown as "≤ 0.0010".
  - Gemma fact share is 0.248 and answer identity 0.156. Mistral fact share is 0.125 and answer identity 0.382.
  - "Larger component in Mistral" is true: 0.382 > 0.125. In Gemma it is not (0.156 < 0.248).
- **Sentence 1 of the exploratory pair:** It matches the INTERPRETATION.md "both models show it" sentence verbatim and is labelled "exploratory analysis that was not preregistered".
- **Banned words:** none found in the paper.
- **Abstract length:** about 198 words by my crude count (record says 197), against the 200 limit. It is borderline but within the limit.

## 2. Problems
1. **Appendix cites an uninstalled record.** The appendix item "D-P2R (layout)" refers to `reports/pending_frozen_changes/P2R/D-P2R-20261205-layout.md`, which is not installed in `prereg/deviations/`. These items depend on it:
   - the D4, MoM, null and G-ceiling rows now in `tab:p2rdfour`, which contradicts 5(c) "the appendix holds only the sensitivity tables";
   - the cut of the sentence "Table~\ref{tab:p2r} gives the per-model estimates and rule outcomes.";
   - the shortened answer-identity sentence.

   Install the record before submission.
2. **P2 sensitivity table move has no record.** In commit 7307b43 the P2 `tab:sens` table moved to the appendix (new section "S2 sensitivities") and the "Sensitivities" paragraph was reordered.
   - D-P2R-20261205-layout.md does not list this move.
   - Its human decision text says "trim P2R text only".
   - 5(c) section 7 allows changes unrelated to Study 2 only through the G6 gate. This is a Study-2 table.

   Add it to the layout record, or have the human acknowledge it.
3. **Shortened sentence differs from the installed record.** The paper's second exploratory sentence is "answer identity takes x [lo, hi] ... in Mistral it is the larger component (point estimates)". The installed exploratory-additions row 2 reads "the two answer-identity terms take ... answer identity is the larger component, above the remaining fact share". The only cover for the paper's version is the uninstalled layout record. "Larger component" also lost its comparator, so the reader cannot tell what it is larger than. Fix: restore "than the remaining fact share".
4. **Appendix overstates the exploratory wording.** The item "D-P2R (exploratory additions)" says "method and wording fixed before it ran". Only the first sentence was pre-fixed. The answer-identity shares sentence was a post-hoc human decision, and the bootstrap interval for the agreement estimate was also added after the results were seen. Fix: "method and the first sentence fixed before it ran".
5. **"Complete record of deviations" is not complete.** Contribution 3 and the appendix intro claim a complete record of deviations and incidents. The installed records `D-P2R-20261204-session-notes.md` and `D-P2R-20261204T073848Z-modal.md` (move to Modal) are not listed in the appendix. Neither is the 5(c) section 0 disclosure that the first tokenizer check ran outside the ledger and the memory cap. Either list them or soften "complete".
6. **Environment item is imprecise.** The appendix says "a reproduction of S2 under the setting changed no decision". The reproduction covers only `MALLOC_ARENA_MAX`. `ARROW_DEFAULT_MEMORY_POOL` was applied to the non-gating sets and untested (the record says so). Fix: "under the first setting".
7. **Secondary outcomes D2/D3.** The paper defines them (main.tex line 108) but reports no D2/D3 results for P2 or P2R. The P2R `numbers.tex` has `prIccDTwo` and `prIccDThree` macros that no tex file uses. I could not confirm that P2 section 6 requires reporting them. Either report them or state that they are not reported. This item and the next are the only candidates for "preregistered test missing from the paper".
8. **Other P2 reporting items not found.** I found no paper text for the P2 reporting items "count of undefined D1/D4 curves per model" or "share of total variance including relation". I did not check the P2R macros for these. Confirm they are reported elsewhere (for example in `reports/p2r/RESULTS.md`).
9. **Title.** "Two Preregistered Studies" now sits beside a third preregistration, the replication. This is minor but could be read as an undercount.
10. **Abstract omits the exploratory result.** The abstract carries the caveated S but no exploratory clause. That was the human's choice A in the record, so it is allowed. The reader's only abstract-level cue is "which includes answer-token identity", and in Mistral answer identity is the larger share. This is a disclosed limit, not an error.

## 3. Per-claim table

| id | quote (short) | evidence | scope | status | problem | fix |
|---|---|---|---|---|---|---|
| A-S | "A preregistered replication... fact share, which includes answer-token identity, above zero in both Gemma and Mistral" | `p2_decision.json` `null_lt_0.01` true in both; cell R1 | correct prompts, 2 new models | CONFIRMATORY (S-caveat deviation installed) | none | none |
| L2 | contribution 2 Lg | same | same | CONFIRMATORY | none | none |
| L3-a | Lg paragraph start | same | same | CONFIRMATORY | none | none |
| L3-b | tally sentence + `tab:p2rtally` | `four_family_summary.json` (`prTally*`) | 4 families, not independent | CONFIRMATORY (5(b)) | none | none |
| L3-c | `tab:p2r` per-model table | `p2_decision.json` | per model | CONFIRMATORY | D4/MoM/null/G rows moved (item 1) | install layout record |
| L3-d | "preplanned expl refit... 0.246 / 0.125" | `EXPLORATORY_p2r_object.json` | point estimates | EXPLORATORY, labelled (section 6) | none | none |
| L3-e | "exploratory analysis not preregistered... 0.248 [0.148, 0.343], p ≤ 0.0010; 0.125 [0.069, 0.188]" | `EXPLORATORY_objnull_*.json` | correct prompts, 2 models | EXPLORATORY, labelled; wording pre-fixed | none | none |
| L3-f | "answer identity takes 0.156 / 0.382 ... in Mistral it is the larger component (point estimates)" | same JSONs | same | EXPLORATORY (the sentence has \expl); not pre-fixed | items 1, 3 | restore the comparator; install layout record |
| L4 | Discussion Lg | same as A-S | same | CONFIRMATORY | none | none |
| L5 | Conclusion Lg | same as A-S | same | CONFIRMATORY | none | none |
| Lim-1 | "adds two families... reported in Section~\ref{sec:p2}" | 5(c) | n/a | per 5(c) | none | none |
| Lim-2 | "at most nine billion parameters (nominal...)" | fixed edit (ii) | n/a | per 5(c) | none | none |
| FE-i..iv | "in \llama{} and \olmo{}" and the rules caption | fixed edits (i)-(iv) | n/a | per 5(c) | none | none |
| App-1 | "D-P2R (analysis environment)" | installed record | n/a | deviation | item 6 | wording |
| App-2 | "D-P2R (abstract wording)" | S-caveat record | n/a | deviation | none | none |
| App-3 | "D-P2R (exploratory additions)... method and wording fixed before it ran" | installed record | n/a | deviation | items 4, 8 (the exploratory-additions record covers the agreement interval) | wording |
| App-4 | "D-P2R (layout)" | pending, uninstalled | n/a | deviation | item 1 | install |
| App-5 | `tab:p2rdfour` | `p2_decision.json` | per model | CONFIRMATORY | item 1 | install layout record |
| App-6 | `tab:prsens` / `prsens.tex` | sets under `results/P2Ranalysis/*` | per model | preregistered, non-gating | not checked row by row; check_numbers passed on it | none |
| App-7 | "Agreement interval (expl)... no interval was preregistered" | `EXPLORATORY_h3_rho_boot.json` | 196 facts | EXPLORATORY, labelled | none | none |
| App-8 | `tab:sens` (P2) now in appendix | P2 sets | per model | CONFIRMATORY | item 2 | record the move |
| C-3 | "complete record of... deviations" | appendix | n/a | n/a | item 5 | list or soften |
| T | "Two Preregistered Studies" | n/a | n/a | n/a | item 9 | consider rewording |

VERDICT: REVISE
