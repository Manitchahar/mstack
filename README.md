# mstack

A lean, zero-overlap set of **7 agent skills** and **5 standing rules** for **T3 Code**, **Claude Code**, **Codex**, and **Antigravity**.

Built following modern agent-harness best practices:
- **Short global rules, hard guardrails:** Keep `CLAUDE.md` / `AGENTS.md` strictly to non-discoverable constraints, and back merge safety with deterministic deny rules/hooks instead of prompt essays.
- **Zero sibling hijacking:** 7 non-overlapping skills instead of 50+ competing prompts.
- **Explicit triggers for heavy workflows:** `full-stop`, `council`, and `oss-hunt` set `disable-model-invocation: true` so agents never spin up 3 flagship models or open PRs accidentally.

## Skills

| Skill | Trigger | What it does |
| :--- | :--- | :--- |
| **`file-pr`** | *"file / open a PR"* | Writes concise, why-first PRs following the target repo's conventions and AI-disclosure policy. |
| **`babysit-pr`** | *"babysit / watch PR"* | Watches CI & review comments via T3's `watch_pull_request` (or bundled `scripts/pr-wait`) without polling loops. |
| **`full-stop`** | `/full-stop` *(manual)* | End-to-end prove → review → open PR → babysit to green CI. **Never merges.** |
| **`council`** | `/council` *(manual)* | 3-provider parallel adversarial review checking correctness + blast radius; **only runtime-proven findings survive**. |
| **`oss-hunt`** | `/oss-hunt` *(manual)* | Finds CPU-testable, unclaimed, high-signal open issues in `vLLM`, `SGLang`, `LMDeploy`, `Cline`, `ADK`, or custom repos with duplicate-PR & policy due diligence. |
| **`roast-check`** | Drafting posts / READMEs | Fact-checks public claims against real code/benchmarks (*"how would engineers roast this?"*), strips AI slop, and outputs a draft only. |
| **`lab-check`** | Reviewing `.ipynb` / benches | Audits Colab/inference notebooks against native benchmark validity checks, renders visual delta vs. prior labs, and drills interview questions. |

## Install

### Windows (PowerShell)
Creates directory junctions (no admin required) across `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`, `~/.gemini/antigravity/skills`, and any T3 Antigravity provider configs:

```powershell
git clone https://github.com/Manitchahar/mstack.git
.\mstack\scripts\install.ps1
```

### macOS / Linux
```bash
git clone https://github.com/Manitchahar/mstack.git
bash ./mstack/scripts/install.sh
```

## Standing Rules & Guardrails

See [`rules/standing-directions.md`](rules/standing-directions.md) for the 5 minimal global rules.

For hard merge protection in Claude Code (`~/.claude/settings.json`), pair `full-stop` with deny rules:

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

## Credits

- PR lifecycle & council foundation adapted from Theo Browne's [`t3dotgg/tstack`](https://github.com/t3dotgg/tstack).
- Runtime-proven adversarial review, blast-radius, benchmark-vetting, and unslop ideas adapted from Lauren Tan's [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack).
