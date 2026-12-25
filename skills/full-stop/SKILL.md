---
name: full-stop
description: End-to-end PR shipping workflow that proves, reviews, files, and babysits a PR to green CI without merging. Invoke explicitly with /full-stop or 'full stop'.
disable-model-invocation: true
---

# Full Stop

Complete the task end-to-end until the PR is green and ready for human merge. **Never merge.**

## Guardrails

- Work only on the requested feature branch. Check the actual base and remote before pushing. Ask before rewriting shared history. This workflow cannot grant extra permissions.
- **Strictly forbidden:** merging, enabling auto-merge, entering a merge queue, pushing directly to `main`/`master`, or delegating a merge. Confirm auto-merge is off before starting and before every push.
- **Leave no processes behind:** Stopping a background task may not stop its child processes, mainly on Windows. After you stop a test run or it times out, list the processes whose command line contains your own scratch or worktree path. End only those and their children, then confirm that none remain. Never end a process you did not start.

## Pipeline

1. **Finish the change:** Ensure you are on a feature branch (not `main`). Make the smallest change that solves the goal and delete any superseded dead code.
2. **Prove it at runtime:** Run the real app/CLI/tests on realistic inputs (not mocks alone). Lock real bug fixes with a focused regression or property test when it fits the repo's testing bar.
3. **Review the diff:** If the user named a reviewer model, run `review-loop` with it. Otherwise, review the full diff yourself. Fix proven bugs and rerun the affected checks.
4. **Open the PR:** Check against the latest target branch, then follow `file-pr` (respecting the repo's template and AI-disclosure policy).
5. **Babysit to green:** Follow `babysit-pr` (`watch_pull_request` in T3 Code, or `pr-wait` outside T3) to monitor CI and review comments. Prove every follow-up fix locally before pushing.
6. **Stop at the gate:** Verify on live GitHub that the PR is open, up to date with base, mergeable, not draft/`WIP:`, auto-merge is off, required checks are green, and review threads are addressed. Unwatch and hand off.

## Questions and draft status

Answer questions and investigate concerns without changing the PR. Only change the title or draft/ready state when the user explicitly requests that specific change. Preserve existing drafts and report them as blocked. If auto-merge is enabled, pause before pushing and report it.

## Handoff Report

Always report: PR URL, head SHA, readiness state (`ready` / `waiting on approval` / `blocked`), exact proof run, review outcome, risks, and explicit confirmation that the PR is **open and unmerged**.
