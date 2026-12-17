---
name: council
description: Multi-provider adversarial code review combining 3 independent models, blast-radius analysis, and runtime-proven findings only. Invoke explicitly with /council or 'council'.
disable-model-invocation: true
---

# Council (Adversarial Multi-Model Review)

Run an independent 3-provider adversarial review panel on the current diff or design, checking both **correctness** and **blast radius**, where **only findings backed by code inspection or an actual run survive**.

## Preparation

Before spawning reviewers, address known issues and run local checks so reviewers aren't wasting rounds on obvious breakage.

## Panel Composition

Spawn **3 read-only delegates in parallel** from **3 distinct model providers** at high reasoning effort (or whichever models the user names). In T3 Code, use `delegate_task` with your configured cross-provider pool (e.g., Claude Opus + GPT Sol + Gemini Hydrogen — preserve the primary orchestrator account's quota if configured in global rules).

Instruct every reviewer to:
1. **Hunt real bugs & invariants:** Find logic bugs, edge cases, race conditions, state corruption, and security issues.
2. **Check blast radius beyond the diff:** Trace callers, consumers, schemas, and downstream invariants outside the touched lines that this change could silently break.
3. **Prove or drop:** Every blocker must cite exact file/lines and either a concrete failure trace or a runnable repro command. Speculative *"this might be an issue"* nits, style preferences, and requests for redundant tests do **not** count as blockers.
4. **Score out of 10** (when reviewing code or `council N`). Do not deduct points for missing permanent tests on narrow fixes or UI polish when runtime proof is provided.

## Running Rounds

- Wait for all 3 delegates in a round to finish before editing any files.
- Independently verify every reported finding against the live code — **run the repro** for disputed findings. Drop unverified nitpicks.
- Fix proven bugs with the smallest change possible and run a fresh round (up to 3 rounds; 5 for security/auth/data loss) until all delegates reach `N/10` (default `9/10`) or report zero proven blockers.
- **Anti-scope-creep stop:** If review fixes start inflating PR scope meaningfully, stop and ask the user.

## Reporting

Present a concise delta-first summary of proven bugs fixed vs. dismissed nits, plus the score table:

```markdown
## Council Review (Rounds: 2)

| Delegate | Round 1 | Round 2 | Key Proven Finding |
| --- | --- | --- | --- |
| Claude Opus | 7/10 | 9/10 | ... |
| GPT Sol | 8/10 | 10/10 | ... |
| Gemini Hydrogen | 7/10 | 9/10 | ... |
```

Write `no score` if a delegate omits one; never invent scores. If a PR is open and the target repo welcomes it, update the PR description with the table instead of posting extra comments.
