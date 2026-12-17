---
name: full-stop
description: End-to-end PR shipping workflow that proves, reviews, files, and babysits a PR to green CI without merging. Invoke explicitly with /full-stop or 'full stop'.
disable-model-invocation: true
---

# Full Stop

Complete the task end-to-end until the PR is green and ready for human merge. **Never merge.**

## Guardrails

- Authorized: commit, push, rebase, `--force-with-lease` on this task's branch, and run direct runtime/CLI/browser verification without asking first.
- **Strictly forbidden:** merging, enabling auto-merge, entering a merge queue, pushing directly to `main`/`master`, or delegating a merge. Confirm auto-merge is off before starting and before every push.

## Pipeline

1. **Finish the change:** Ensure you are on a feature branch (not `main`). Make the smallest change that solves the goal and delete any superseded dead code.
2. **Prove it at runtime:** Run the real app/CLI/tests on realistic inputs (not mocks alone). Lock real bug fixes with a focused regression or property test when it fits the repo's testing bar.
3. **Open the PR:** Rebase onto latest `origin/main`, then follow `file-pr` (respecting the repo's template and AI-disclosure policy).
4. **Babysit to green:** Follow `babysit-pr` (`watch_pull_request` in T3 Code, or `pr-wait` outside T3) to monitor CI and review comments. Prove every follow-up fix locally before pushing.
5. **Stop at the gate:** Verify on live GitHub that the PR is open, up to date with base, mergeable, not draft/`WIP:`, auto-merge is off, required checks are green, and review threads are addressed. Unwatch and hand off.

## WIP on User Pushback

If the user questions or pushes back on an open PR, immediately mark it WIP before editing:
1. Convert to draft (`gh pr ready --undo`) and prefix the title with `WIP:`.
2. Confirm auto-merge is disabled.
3. Keep draft + `WIP:` until resolved and verified, then restore ready status (`gh pr ready`) so CI re-runs cleanly.

## Handoff Report

Always report: PR URL, head SHA, readiness state (`ready` / `waiting on approval` / `blocked`), exact proof run, review outcome, risks, and explicit confirmation that the PR is **open and unmerged**.
