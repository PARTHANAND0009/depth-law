# P2R on Modal: quickstart (one run of `scripts/p2r_modal.py`; about USD 4–6 of credits, hard cap USD 7.00)
1. Modal dashboard → **Secrets** → Create → Custom, name `p2r-tokens`, two keys: `GH_TOKEN` (GitHub token, Contents: read and write on depth-law) and `HF_TOKEN` (account that accepted https://huggingface.co/google/gemma-2-9b). Type the tokens nowhere else.
2. On the Mac, in Terminal, one command at a time:
```bash
curl -LsSf https://astral.sh/uv/install.sh | sh && source "$HOME/.local/bin/env"
uvx --python 3.12 modal setup
curl -fsSLo ~/p2r_modal.py https://raw.githubusercontent.com/PARTHANAND0009/depth-law/22c00e0ccb64b5bd6fe1b5ee37b2d99a639260a8/scripts/p2r_modal.py
shasum -a 256 ~/p2r_modal.py
cd ~ && caffeinate -i uvx --python 3.12 modal run --detach p2r_modal.py
```
- `modal setup` opens the browser once to log in. `shasum` must print `d5a7872a5d25…`; any other value: stop and tell Claude.
- The first run builds the image (torch install, several minutes, no GPU). Then **phase A** (CPU only: tag, checks, 51.5 GB download)
  ends with a `PHASE A DONE` box; **phase B** (RTX PRO 6000) ends with a `####` box. About 1.5–2 h in all.
- `--detach`: closing the terminal or the lid does not stop it. Logs: dashboard → Apps → `p2r-session`.
- Success: the last box says `## RESULTS SAFE ON GITHUB: YES`. Send Claude a screenshot and say "verify the P2R sync".
- Any `FATAL`, `FAILED`, `ENDED ABNORMALLY` or `NOT STARTING` line: screenshot it to Claude at once.
- **Never run it a second time** (it refuses anyway) and **never stop the app** in the dashboard unless Claude says so.
- **Do not delete** the volume `p2r-vol` until Claude has verified the sync (it holds a full copy of the results).
