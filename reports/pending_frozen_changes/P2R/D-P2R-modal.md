# D-P2R-modal (pending; pre-session; the human installs it in prereg/deviations/)

The P2R session runs on Modal (serverless containers, paid from Modal credits) instead of a rented Jarvislabs VM.
`scripts/p2r_modal.py` (not frozen) starts `scripts/p2r_modal_session.sh` (not frozen) in two containers. The script
runs the frozen runbook `reports/p2r/GPU_RUNBOOK_P2R.md` steps 6–12 with the frozen code at tag `prereg-P2R`: the
driver, the weights check, the patching tests, the push loop and the verify script. Phase A copies this file, with
the session values added below, to `p2_syncdest/_p2r_preflight/` and pushes it before any model weights are
downloaded.

The following are operational differences from the runbook text. None of them changes the measurement, materials,
models, order, outcomes or analysis.

1. **Platform and GPU:** the GPU is a Modal `RTX-PRO-6000`, which is the GPU type of P2 (amendment section 4). The GPU
   name and NVIDIA driver version are checked and recorded in `_p2r_preflight/phaseB_started.json`. The session
   refuses to run on a GPU whose name lacks "RTX PRO 6000" or on a driver below 580. P2 ran on driver 595.91.07, and
   the Modal documentation states 610.57.04.
2. **Budget:** the INR 700 cap, set-up included, is applied as USD 7.00, using INR 100 per USD. This is higher than
   any 2026 rate seen, so the cap is not exceeded. Costs are computed at Modal list prices, with the CPU and memory
   limits charged in full: phase A USD 0.633/h, phase B USD 4.536/h, plus a fixed USD 0.25 margin. Phase B's hard
   stop is a Modal function timeout, set to the minutes the cap leaves after phase A. Phase B is not started if that
   is under 70 minutes. This replaces the OS shutdown timer of runbook step 3, and billing ends when the container
   ends.
3. **Driver budget:** BALANCE_INR for the frozen driver is chosen so that its minute budget equals the phase B minutes
   left minus 10. The driver runs under `timeout`, which ends it 1 minute after its own budget stop. On a VM, the
   driver's `shutdown` would do this; on Modal, that `shutdown` does nothing. The copy-back and verification then run.
   The frozen driver formula, pilot gate, fallbacks and deviation records are unchanged.
4. **Split and order:** phase A runs on a CPU-only container and does the following, in order: the tag is created and
   pushed, the frozen hashes are checked, the branch and this note are pushed, model access and `check-hub` are
   checked, the pinned-commit downloads go into the Modal volume `p2r-vol` (HF_HOME=/vol/hf), and `set-ref`,
   `check-cache` and the attention check run. Phase B, on the GPU, does the following: the run checkout is made again
   at the tag and its hashes are checked; the patching tests run; the 60 s sync loop starts; the budget is computed;
   `check-cache` runs again (`weights_observed_at_start.json`); the driver runs; then copy-back and verification. The
   sync loop starts in phase B, before the patching tests. Phase A pushes at each of its steps.
5. **Environment:** the main environment is built into the Modal image, before any container runs, from
   `requirements-gpu.txt` at the tag, with Python 3.12 and `setuptools==80.9.0` for the editable install. Its
   `pip freeze` is kept in the image. Phase A's checks use this environment, including its `huggingface_hub==2.4.0`;
   the runbook uses a separate download environment. Phase B checks that the image's requirements file is
   byte-identical to the tag's.
6. **Once only:** phase B refuses to run if `_p2r_preflight/phaseA_done.json` is missing. It also refuses if
   `_p2r_preflight/phaseB_started.json` already exists on the branch; this covers a Modal restart or a second launch.
   Phase A refuses if the branch already exists. Either case is reported to Claude; neither is retried.
7. **Copies:** every phase also copies its outputs and logs to the volume (`p2r_out/`). If the GitHub push fails, a
   copy survives on the volume. This takes the place of the runbook's "pause the instance, keep the disk" rule.
8. **Verification:** as in the VM bootstrap, the branch is cloned fresh and `scripts/p2_verify_sync.py` is run on it.
   The provenance files must be present with empty `differences`. The end box says `RESULTS SAFE ON GITHUB: YES` only
   if both checks pass. Claude repeats the verification off Modal.

## Session values (filled in by phase A)
