# D-P2R-20261205-submission-appendix: appendix additions at submission (written by Claude; installed by the human)

**Status:** layout deviation from amendment `prereg/amendments/A_P2R_new_families.md` section 5(c) ("The appendix
holds only the sensitivity tables of section 5(d)"; "Nothing else"). Not an amendment. Written after all P2R outputs
were seen. No number, test, threshold, fixed sentence, caption or outcome changes; the outcome stays cell R1. No
main-text sentence changes; the body still ends on page 8.

**Human decision** (2026-12-05): "Yes: add the appendix sentence citing Gemma-2 and Mistral-7B with licences (Gemma
Terms of Use, Apache-2.0), recorded as a layout deviation. Also add to the appendix: total GPU time from the run
logs, library and inference versions from the pinned environment, and a B4 sentence stating the data is factual QA
from public datasets with no offensive-content screening."

## Changes (all in Appendix "Data, licences and release", plus one clause in the Deviations list)
1. Licences paragraph, new first sentence: "The replication models are Gemma-2-9B (Gemma Team, 2024), under the
   Gemma Terms of Use, and Mistral-7B-v0.1 (Jiang et al., 2023), under Apache-2.0." Two bib entries added
   (`gemmateam2024gemma2`, arXiv:2408.00118; `jiang2023mistral`, arXiv:2310.06825); `scripts/verify_bib.py`: ok
   (39 entries).
2. New paragraph "Content": the data are factual question-answer pairs about public entities from public
   datasets; they were not screened for offensive content.
3. New paragraph "Compute and software": logged GPU time per study and in total, and library versions. All values
   are generated macros (`cmpGpuMinRepl`, `cmpGpuMinTotal`, `cmpGpuNRuns`, `verLib*`) from
   `results/submission/compute_env.json` (EXPLORATORY, descriptive; `analysis/submission/compute_env.py`; ledger
   "EXPLORATORY submission: logged GPU time and library versions"). Rule: last minus first log timestamp per GPU
   run, the same rule as the existing `cmpGpuMinHr`/`cmpGpuMinPTwo`; container start-up and model download are not
   logged and not counted.
4. Deviations list, layout item: adds "the replication models' citations and licences and the compute and software
   paragraph were added to Appendix (data) at submission".

## Unchanged
Every 5(c) fixed sentence (L1-L5), every caption, every table, every number in the main text.
