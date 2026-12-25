---
name: council
description: Multi-provider adversarial code review combining independent models, blast-radius analysis, and runtime-proven findings only. Invoke explicitly with /council [models] or 'council'.
disable-model-invocation: true
---

# Council (Adversarial Multi-Model Review)

Run an independent multi-model adversarial review panel on the current diff or design, checking both **correctness** and **blast radius**, where **only findings backed by code inspection or an actual run survive**.

## Preparation

Before spawning reviewers, address known issues and run local checks so reviewers aren't wasting rounds on obvious breakage.

Wait for those checks to exit before you spawn reviewers. Then check free RAM and CPU. If less than about 3 GB of RAM is free or the CPU is full, let your own work finish first or start the reviewers one after another. Keep the same number of reviewers and the same tests.

## Panel Composition

Spawn **read-only delegates in parallel** at high reasoning effort using the **models named in the invocation** (e.g., `/council <model-1>, <model-2>, <model-3>`). If no models are named, default to **3 distinct providers** from your configured delegate pool (preserving the primary orchestrator account's quota if set in global rules). In T3 Code, use `delegate_task`.

Instruct every reviewer to:
1. **Hunt real bugs & invariants:** Find logic bugs, edge cases, race conditions, state corruption, and security issues.
2. **Check blast radius beyond the diff:** Trace callers, consumers, schemas, and downstream invariants outside the touched lines that this change could silently break.
3. **Prove or drop:** Every blocker must cite exact file/lines and either a concrete failure trace or a runnable repro command. Speculative *"this might be an issue"* nits, style preferences, and requests for redundant tests do **not** count as blockers.
4. **Score out of 10** (when reviewing code or `council N`). Do not deduct points for missing permanent tests on narrow fixes or UI polish when runtime proof is provided.

## Running Rounds

- Wait for all delegates in a round to finish before editing any files.
- Independently verify every reported finding against the live code — **run the repro** for disputed findings. Drop unverified nitpicks.
- Fix proven bugs with the smallest change possible and run a fresh round (up to 3 rounds; 5 for security/auth/data loss) until all delegates reach `N/10` (default `9/10`) or report zero proven blockers.
- **Anti-scope-creep stop:** If review fixes start inflating PR scope meaningfully, stop and ask the user.

## Reporting

Present a concise delta-first summary of proven bugs fixed vs. dismissed nits, plus the score table:

```markdown
## Council Review (Rounds: 2)

| Delegate | Round 1 | Round 2 | Key Proven Finding |
| --- | --- | --- | --- |
| `<model-1>` | 7/10 | 9/10 | ... |
| `<model-2>` | 8/10 | 10/10 | ... |
| `<model-3>` | 7/10 | 9/10 | ... |
```

Write `no score` if a delegate omits one; never invent scores. If a PR is open and the target repo's rules require AI disclosure, update the PR description with the table instead of posting extra comments.
