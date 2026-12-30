---
name: cloud-offload
description: Pick the right cloud machine and run builds, tests, scripts, benchmarks, or GPU jobs off this PC using Kaggle CLI (free CPU or T4 x2), Google Cloud Shell (free Linux CPU via temp SSH), Google Colab CLI (compute-unit GPUs/TPUs/SSH), Antigravity Remote Agents, or the small Linux VM inside Gemini Task mode. Use when the user asks to offload work, save local RAM/CPU, run something in the cloud, check cloud quotas, or pick between Kaggle, Cloud Shell, Colab, AGY Remote Agents, or Oracle Cloud Always Free.
---

# Cloud Offload

Offload heavy work from this PC using the cheapest verified cloud machine that fits the job. Always check live quota/balance before launching, clean up temporary access and VMs after, and stay inside each service's rules.

## Step 1: Pick the Right Machine

| Machine | Verified Setup | Hardware (as checked 2026-12-26) | Cost / Quota | Best For |
|---|---|---|---|---|
| **Kaggle CPU** | `kaggle 2.2.6` | 4 CPUs, ~30 GB RAM, ~19.5 GB output disk | Free, no weekly cap (12 hr max run) | Heavy batch CPU builds, tests, data jobs (saves GPU + Colab units) |
| **Kaggle GPU** | `kaggle 2.2.6` | 4 CPUs, 31.3 GB RAM, 2 × Tesla T4 (`15360 MiB` each; PyTorch `2.11.0+cu130`) | Free, `30.00h/week` (resets Sat 00:00 UTC; `20.00h/week` TPU) | Free T4 ×2 ML/CUDA/vLLM batch jobs |
| **Google Cloud Shell** | `gcloud.cmd` (signed-in CLI) | 4 logical CPUs, 15.6 GB RAM, ~4.5 GB free `$HOME` (Linux x86_64) | Free, `50h/week` (40 min idle stop, 12 hr max) | Quick interactive Linux commands, small builds/tests (Python, Node, GCC, Rust, Java, Docker, Git) |
| **Google Colab** | `colab.exe 0.8.1` (signed-in CLI) | CPU, `T4`/`L4`/`G4`/`H100`/`A100`, TPU (`V5E1`/`V6E1`), `--high-mem` | Spends compute units (check the live balance with `colab usage`) | L4/A100/H100, high-RAM, or interactive SSH (`colab ssh --proxy-mode`) |
| **AGY Remote Agents** | `agy 1.6.4` (`--remote-agent`) | Google-managed cloud sandbox | Free tier baseline models + weekly quota | Long Antigravity-only coding tasks (user runs interactively) |
| **Gemini remote computer** | A Gemini web agent in Task mode | 2 vCPUs, ~8 GB RAM, 20 GB disk, no GPU, **no internet by default** | Included with Gemini Task mode; uses that account's Gemini limits | Small self-contained scripts and calculations with no installs |
| **Oracle Always Free** | Needs sign-up | 2 OCPUs, 12 GB RAM (`VM.Standard.A1.Flex`, ARM64 Linux) | Free after real card verification (~$1 hold) | Future always-on remote T3 Code host |

**Default order:**
1. **Batch CPU jobs:** Kaggle CPU (`"enable_gpu": false`).
2. **Quick Linux commands / small builds:** Google Cloud Shell.
3. **Free T4 ×2 GPU jobs:** Kaggle GPU (`"machine_shape": "NvidiaTeslaT4"`).
4. **L4/A100/H100, high-RAM, or real SSH dev VM:** Google Colab (confirm with the user before spending compute units).
5. **Small offline script, when a Gemini web agent is already available:** Gemini remote computer.
6. **Long Antigravity coding tasks:** Tell the user to launch `agy --remote-agent` or [antigravity.google](https://antigravity.google).

## Step 2: Run Workflows

### Kaggle CLI (`kaggle 2.2.6`)
1. Check quota and auth: `kaggle quota`.
2. Create a scratch folder with the script/notebook and `kernel-metadata.json`:
   - Set `"is_private": true`.
   - CPU mode: `"enable_gpu": false`, `"enable_tpu": false`.
   - GPU mode: `"enable_gpu": true`, `"machine_shape": "NvidiaTeslaT4"` (always specify `machine_shape` explicitly; legacy P100 is retired).
   - Set `"enable_internet": true` only if the job needs downloads (requires phone-verified account).
3. Push:
   - CPU: `kaggle kernels push -p <dir> -t <seconds>`
   - GPU: `kaggle kernels push -p <dir> --accelerator NvidiaTeslaT4 -t <seconds>`
4. Poll `kaggle kernels status <user/slug>` until `COMPLETE`, `ERROR`, or `CANCELLED`.
5. Download results: `kaggle kernels output <user/slug> -p <out>`, then inspect the `.log` and downloaded files to confirm the job actually succeeded.

### Google Cloud Shell
- Follow the exact REST + temporary RSA-3072 SSH flow in [cloud-shell.md](./references/cloud-shell.md).
- Key gotchas: send the public key as **`TYPE DATA` only (no comment)** using RSA-3072, remove the key via `:removePublicKey` in a `finally` block, delete local temp key files, and keep `$HOME` under **5 GB** (everything outside `$HOME` resets).

### Google Colab CLI (`colab.exe 0.8.1`)
1. Check balance and running VMs first: `colab usage` and `colab sessions`.
2. State the accelerator/unit impact before starting a session.
3. Prefer `colab run` (starts a fresh VM, runs a script, releases the VM after).
4. For persistent sessions, use `colab new -s <name> [--gpu T4|L4|G4|H100|A100] [--tpu V5E1|V6E1] [--high-mem]` or `colab ssh -s <name> --rm`.
   - T3 Code SSH integration (when requested): `ProxyCommand colab ssh --proxy-mode -s <name>` in `~/.ssh/config`.
5. Pull outputs (`colab download`) or mount Google Drive (`colab drivemount`) before stopping.
6. Verify cleanup: run `colab stop --all` (when no sessions should stay alive) and re-check `colab usage` (`Usage rate: 0.00/hr`, `Active assignments: 0`).

### AGY Remote Agents (`agy 1.6.4`)
- `--remote-agent` does **not** support `--print` yet, and `agy acp` has no `--remote-agent` flag.
- Tell the user to launch it interactively via [antigravity.google](https://antigravity.google) or `agy --remote-agent` (`--new-project`, `--project "<name>"`, `-c`, or `agy agentview --remote-agent`).
- Do **not** confuse `--remote-agent` with `--remote-control` (Remote Control runs locally and saves no PC RAM).

### Gemini Remote Computer
- Only a Gemini agent can reach it, so delegate the job. Use the prompt and checks in [gemini-remote-computer.md](./references/gemini-remote-computer.md).
- Name the tool: `execute_bash` runs on Google's VM, but the AGY-Gemini connector's `run_command` runs on **this PC**.
- Do not use it for repo test suites or installs. It has no internet by default.

## Step 3: Guardrails

- **Single Kaggle account only:** Never log in to, configure, or rotate across multiple Kaggle accounts (violates Kaggle Terms of Use and risks banning all linked accounts, for both GPU and CPU).
- **No Kaggle tunnels/SSH/RDP:** Never run `ngrok`, `cloudflared`, SSH servers, or RDP on Kaggle (blocked; ban risk).
- **No Cloud Shell as an always-on server / T3 Code host:** 5 GB `$HOME`, 40 min idle stop, 50h/week, ephemeral SSH.
- **No Windows-only agents on Linux:** Windows-only ACP wrappers (`AGY-Gemini`) will not run on Cloud Shell, Kaggle, Colab, or Oracle Linux.
- **LLM benchmarks:** Use official native engine CLIs (`vllm bench throughput`, `vllm bench serve`, `guidellm`), never custom Python timing loops. On T4, pass `--enforce-eager` for vLLM.
- **Secrets & tokens:** Never print, log, or paste API keys, OAuth tokens, or private SSH keys.
- **Reporting:** Always report exact verified hardware, exit status, downloaded artifact paths, and any remaining quota/balance changes.
