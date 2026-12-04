"""P2R GPU session on Modal (NOT frozen; operational). Runs scripts/p2r_modal_session.sh in two Modal containers:
  phase A  CPU only (no GPU billed): tag + frozen hashes, sync branch + deviation note, HF access, check-hub,
           pinned-commit weight downloads into the volume p2r-vol, set-ref, check-cache, attention check.
  phase B  one RTX-PRO-6000 (the P2 GPU type, amendment section 4): GPU/driver check, patching tests, check-cache,
           the frozen driver, copy-back to branch p2r-gpu-session, verification from a fresh clone.
Run once, from any computer with the Modal client logged in (reports/p2r/MODAL_QUICKSTART.md):
    modal run --detach p2r_modal.py
Needs a Modal secret named p2r-tokens with GH_TOKEN (Contents: read and write on the repo) and HF_TOKEN (account that
accepted the Gemma-2 licence). Tokens are read from the secret inside the containers; this file never sees them.
Budget: the amendment's INR 700 cap (set-up included) is applied as USD 7.00 (INR 100 per USD, above the 2026 rates
seen, so the cap is not exceeded), at Modal list prices with the CPU and memory limits below charged in full.
Phase B gets a Modal timeout (hard stop) = the minutes the cap leaves after phase A; it is not started below
MIN_B_MIN. Differences from the runbook: reports/pending_frozen_changes/P2R/D-P2R-modal.md.
"""
import json
import math
import os
import subprocess

import modal

REPO = "https://github.com/PARTHANAND0009/depth-law.git"
TOOLS_COMMIT = "81c3386a22775ec929631d7f22905fbd6df32b34"      # commit holding the session script below (master)
SESSION_SHA256 = "ee9eff70fddf6f61b5ed530fcedb134b9196c6132951ed8c076d25d8bdd55a03"  # sha256 of scripts/p2r_modal_session.sh at TOOLS_COMMIT
TAG_SHA = "005767724aa9012d1483c41ee122a715a6566cea"  # prereg-P2R: the environment is built from its requirements

# Modal list prices (modal.com/pricing, read 2026-12-04): GPU RTX PRO 6000, CPU per physical core, memory per GiB.
GPU_USD_S, CORE_USD_S, GIB_USD_S = 0.000942, 0.0000131, 0.00000222
A_CPU, A_MEM_MIB = (4, 8), (16384, 32768)     # (request, limit)
B_CPU, B_MEM_MIB = (4, 8), (65536, 98304)
RATE_A_USD_H = round((A_CPU[1] * CORE_USD_S + A_MEM_MIB[1] / 1024 * GIB_USD_S) * 3600, 6)               # limits, in full
RATE_B_USD_H = round((GPU_USD_S + B_CPU[1] * CORE_USD_S + B_MEM_MIB[1] / 1024 * GIB_USD_S) * 3600, 6)
CAP_USD = 7.00        # INR 700 at INR 100 per USD
MARGIN_USD = 0.25     # orchestrator container, image builds, rounding
MIN_B_MIN = 70        # phase B planning minimum: about 13 min before the driver + the pilot's 3-carrier projection + 10
A_TIMEOUT_MIN = 90

app = modal.App("p2r-session")
vol = modal.Volume.from_name("p2r-vol", create_if_missing=True, version=2)
secrets = [modal.Secret.from_name("p2r-tokens", required_keys=["GH_TOKEN", "HF_TOKEN"])]
image = (
    modal.Image.debian_slim(python_version="3.12")
    .apt_install("git", "rsync", "procps", "ca-certificates")
    .run_commands(
        f"git clone -q {REPO} /opt/p2r_tools && git -C /opt/p2r_tools checkout -q --detach {TOOLS_COMMIT}",
        f"echo '{SESSION_SHA256}  /opt/p2r_tools/scripts/p2r_modal_session.sh' | sha256sum -c",
        "python3 -m venv /opt/p2r_venv",
        f"git -C /opt/p2r_tools show {TAG_SHA}:requirements-gpu.txt > /opt/p2r_venv/requirements-gpu-at-build.txt",
        "/opt/p2r_venv/bin/pip install -q --upgrade pip",
        "/opt/p2r_venv/bin/pip install -q -r /opt/p2r_venv/requirements-gpu-at-build.txt setuptools==80.9.0",
        "/opt/p2r_venv/bin/pip freeze > /opt/p2r_venv/pip-freeze.txt",
    )
)
light = modal.Image.debian_slim(python_version="3.12")


def plan_b(spent_a_usd: float) -> int:
    """Phase B hard stop (min): what the cap leaves after phase A and the margin, at the phase B rate."""
    return math.floor((CAP_USD - spent_a_usd - MARGIN_USD) / RATE_B_USD_H * 60)


def session_env(base: dict, hard_min: int = 0) -> dict:
    return dict(base, HOME="/root", P2R_VOL="/vol", HF_HOME="/vol/hf", P2R_VENV="/opt/p2r_venv",
                P2R_TOOLS_COMMIT=TOOLS_COMMIT, P2R_CAP_USD=f"{CAP_USD:.2f}", P2R_RATE_A_USD_H=str(RATE_A_USD_H),
                P2R_RATE_B_USD_H=str(RATE_B_USD_H), P2R_MARGIN_USD=f"{MARGIN_USD:.2f}", P2R_HARD_MIN=str(hard_min))


def _run(phase: str, hard_min: int = 0) -> int:
    os.makedirs("/root", exist_ok=True)
    return subprocess.run(["bash", "/opt/p2r_tools/scripts/p2r_modal_session.sh", phase],
                          env=session_env(dict(os.environ), hard_min), cwd="/root").returncode


@app.function(image=image, secrets=secrets, volumes={"/vol": vol}, cpu=A_CPU, memory=A_MEM_MIB,
              timeout=A_TIMEOUT_MIN * 60, retries=0)
def phase_a():
    rc = _run("A")
    vol.commit()
    info = json.load(open("/vol/p2r_phaseA_done.json")) if rc == 0 else None
    return rc, info


@app.function(image=image, gpu="RTX-PRO-6000", secrets=secrets, volumes={"/vol": vol}, cpu=B_CPU, memory=B_MEM_MIB,
              timeout=3 * 3600, retries=0)   # the real hard stop is set per call below (with_options)
def phase_b(hard_min: int):
    rc = _run("B", hard_min)
    vol.commit()
    return rc


@app.function(image=light, timeout=6 * 3600, retries=0)
def session():
    print(f"P2R on Modal: cap USD {CAP_USD:.2f}; budget rates USD/h: phase A {RATE_A_USD_H}, phase B {RATE_B_USD_H}", flush=True)
    try:
        rc, info = phase_a.remote()
    except Exception as e:  # e.g. the phase A timeout
        print(f"PHASE A FAILED: {type(e).__name__}: {str(e)[:300]}\nDo NOT start the run again. Send Claude a screenshot.", flush=True)
        return 1
    if rc != 0:
        print(f"PHASE A FAILED (exit {rc}): see the FATAL box above. The GPU phase was not started.", flush=True)
        return rc
    hard = plan_b(info["phase_a_usd_at_budget_rate"])
    print(f"phase A cost about USD {info['phase_a_usd_at_budget_rate']}; phase B hard stop {hard} min", flush=True)
    if hard < MIN_B_MIN:
        print(f"NOT STARTING THE GPU PHASE: {hard} min < {MIN_B_MIN} min minimum. Send Claude a screenshot.", flush=True)
        return 3
    try:
        rc = phase_b.with_options(timeout=hard * 60).remote(hard)
    except Exception as e:  # the hard stop (timeout) or a lost container
        print(f"PHASE B ENDED ABNORMALLY: {type(e).__name__}: {str(e)[:300]}\n"
              "The sync loop pushed to branch p2r-gpu-session every 60 s. Do NOT start the run again; "
              "do NOT delete the volume p2r-vol. Send Claude a screenshot.", flush=True)
        return 1
    print(f"P2R session finished: phase B exit {rc}", flush=True)
    return rc


@app.local_entrypoint()
def main():
    rc = session.remote()
    print(f"P2R session exit {rc} (0 = complete; see the #### box above)")
