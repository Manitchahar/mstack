# mstack

A set of **13 agent skills** and **5 standing rules** for **T3 Code**, **Claude Code**, **Codex**, and **Antigravity**.

Invoke `eval-skill`, `full-stop`, `council`, `oss-hunt`, and `public` explicitly. Claude Code uses `disable-model-invocation: true` and Codex uses `policy.allow_implicit_invocation: false` in each skill's `agents/openai.yaml`. For example, use `/council` in Claude Code and `$council` in Codex. Other clients may handle discovery differently.

## Skills

| Skill | Trigger | What it does |
| :--- | :--- | :--- |
| **`eval-skill`** | `/eval-skill <skill>` *(manual)* | Compares a skill with a baseline on the same tasks using repeated runs, blind grading and saved evidence. |
| **`catch-up`** | *"catch me up"* | Checks the thread, or all your open PRs, against current files and GitHub, then summarizes what changed, what remains and the best next step. **Read-only.** |
| **`file-pr`** | *"file / open a PR"* | Writes concise, why-first PRs following the target repo's conventions and AI-disclosure policy. |
| **`babysit-pr`** | *"babysit / watch PR"* | Watches CI and review comments via T3's native watcher or the bundled polling script. |
| **`full-stop`** | `/full-stop` *(manual)* | End-to-end prove → review → open PR → babysit to green CI. **Never merges.** |
| **`council`** | `/council [models]` *(manual)* | Independent multi-model reviewers (named at invocation) check the change and affected callers. Blockers need a concrete failure trace or runnable reproduction. |
| **`review-loop`** | `review <model>` | Uses one named reviewer for up to 3 rounds, or 5 for higher-risk changes. Accepts an exact model ID or a clear short name. |
| **`oss-hunt`** | `/oss-hunt` *(manual)* | Finds CPU-testable, unclaimed, high-signal open issues in `vLLM`, `SGLang`, `LMDeploy`, `AIPerf`, `NIXL`, `Mooncake`, `Cline`, `ADK`, or custom repos with duplicate-PR & policy due diligence. |
| **`roast-check`** | Drafting posts / READMEs | Fact-checks public claims against real code/benchmarks (*"how would engineers roast this?"*), strips AI slop, and outputs a draft only. |
| **[`dash`](skills/dash/SKILL.md)** | `dash` | Tunes LLM inference using the current conversation and project. Any text after `dash` adds context. No arguments required. |
| **`public`** | `/public [topic]` *(manual)* | Turns a real result into one strong chart and a short message, then posts it on X and LinkedIn in your open tabs. `redo` and `draft` modes. |
| **`lab-check`** | Reviewing `.ipynb` / benches | Audits Colab/inference notebooks against native benchmark validity checks, renders visual delta vs. prior labs, and drills interview questions. |
| **`cloud-offload`** | *"run this in the cloud"* | Picks Kaggle, Google Cloud Shell, Colab or Antigravity Remote Agents for heavy builds, tests and GPU jobs, checks quota first and cleans up after. |

Type `review helium` to run a review and fix loop. `loop helium` also works. Use plain text to avoid the built-in `/review` command. Explicit forms are `/review-loop <model>` in Claude Code and `$review-loop <model>` in Codex.

If upgrading from `neon-loop`, move old copies out of your skill directories and remove old links before updating. The installers preserve existing paths.

## Install

The installers link skills only. They leave existing links to this checkout alone. They preserve other paths, install the remaining skills and exit with an error listing conflicts. To switch checkouts or update a Windows `-Copy` install, review and move your existing copies to a backup location first. Reopen the client after installing or changing invocation policies.

### Windows (PowerShell)
Creates directory junctions (no admin required) across `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`, `~/.gemini/antigravity/skills`, and any T3 Antigravity provider configs:

```powershell
git clone https://github.com/Manitchahar/mstack.git
.\mstack\scripts\install.ps1
```

Antigravity cannot read junctions, so it gets real copies. After you change or pull skills, refresh them with `.\scripts\install.ps1 -Update`. Old copies move to `~/.mstack-backup`.

### macOS / Linux
```bash
git clone https://github.com/Manitchahar/mstack.git
bash ./mstack/scripts/install.sh
```

## Standing Rules & Guardrails

See [`rules/standing-directions.md`](rules/standing-directions.md) for the 5 minimal global rules.

These optional Claude Code rules in `~/.claude/settings.json` block selected shell commands. Use repository branch protection to enforce merge restrictions across clients.

```json
{
  "permissions": {
    "deny": [
      "Bash(gh pr merge:*)",
      "Bash(git push * main*)",
      "Bash(git push * master*)"
    ]
  }
}
```

## Local checks

Run `python -B -m unittest discover -s tests -v`. Installer tests use disposable profiles and skip unsupported operating systems. The watcher tests replay GitHub responses offline.

Outside T3, `pr-wait` defaults to `ready` and checks the PR head, CI, approvals, threads and merge state. A repository needs no review bot. When Greptile or Macroscope is present, a failed check or stale review blocks readiness. Missing checks after five polls return an unknown result. Use `--until green` for the CI condition alone.

## Credits

- Skill evaluation method adapted from [sorrycc/skills](https://github.com/sorrycc/skills/tree/46dcafce7ec7a8a0ba3524a4647b370661a09465/skills/eval-skill) ([MIT notice](skills/eval-skill/LICENSE)).

- PR lifecycle & council foundation adapted from Theo Browne's [`t3dotgg/tstack`](https://github.com/t3dotgg/tstack).
- Runtime-proven adversarial review, blast-radius, benchmark-vetting, and unslop ideas adapted from Lauren Tan's [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack).
