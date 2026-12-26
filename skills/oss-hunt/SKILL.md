---
name: oss-hunt
description: Find high-signal, CPU-friendly, unclaimed open-source issues in LLM inference and AI repos (vLLM, SGLang, LMDeploy, AIPerf, NIXL, Mooncake, Cline, ADK, or user-specified repos) with due diligence before claiming. Invoke explicitly with /oss-hunt.
disable-model-invocation: true
---

# OSS Hunt

Find real, mergeable open-source issues worth solving — filtering out traps before writing any code.

## Default Target Repos (unless user names others)

- `vllm-project/vllm`
- `sgl-project/sglang`
- `InternLM/lmdeploy`
- `ai-dynamo/aiperf` (DCO sign-off)
- `ai-dynamo/nixl` (DCO sign-off)
- `kvcache-ai/Mooncake` (DCO sign-off; AI-assistance disclosure in the PR template is required)
- `cline/cline`
- `google/adk-python`

## Workflow

1. **Pull fresh candidate issues via `gh`:**
   - Query recently active, open, unassigned issues (prefer bug fixes, tool/parsing/API/routing/CLI/scheduler/config bugs that are **testable on CPU** without multi-GPU hardware unless the user explicitly asks for GPU/kernel work).
   - Skip issues labeled `wontfix`, `stale`, `needs-repro` (unless trivial to repro), or vague feature requests without maintainer buy-in.

2. **Due diligence on every finalist (mandatory — never skip):**
   - **Duplicate PR check:** Search open and recently closed PRs (`gh pr list --repo <owner/repo> --search "<issue-id or keywords>" --state all`) to confirm nobody already opened a fix PR or claimed it in issue comments.
   - **Maintainer signal:** Check if a core maintainer acknowledged the bug or commented on the desired fix direction.
   - **Local testability:** Verify the affected file/module exists on current `main` and can be unit-tested on CPU.
   - **One environment per repo:** Read the code first. Build an environment only for issues that pass the duplicate and maintainer checks. The lead creates at most one venv per repo, before any fan-out, and gives its path to every worker on that repo. Run one large install (such as `torch`) at a time across all workers. Give each worker its own checkout and select it with `PYTHONPATH`. If an issue needs other pinned versions, make a separate venv for it.
   - **Repo policy check:** Read `CONTRIBUTING.md` and `.github/PULL_REQUEST_TEMPLATE*` for AI-disclosure rules, DCO/CLA, and testing requirements.

3. **Rank Top 5 Shortlist:**
   Present a tight table with **Issue link**, **Root problem (1 line)**, **CPU testable?**, **Open PRs/claims**, **Merge odds (High/Med/Low)**, and **Resume/engineering signal**. Recommend #1 clearly and list exact repo contribution rules discovered.

Do not open a PR or post comments until the user picks an issue.
