---
name: roast-check
description: Audit a draft X/LinkedIn post, README claim, launch announcement, or cold outreach email against actual code and benchmarks to catch holes engineers would call out, strip AI slop, and produce a clean draft. Use when drafting or reviewing public posts, outreach, or launch copy.
---

# Roast Check

Protect technical credibility before anything goes public. **Draft only — never auto-post or auto-send.**

## Step 1: Adversarial Fact-Check ("How Would Engineers Roast This?")

Check every claim in the user's draft against the **actual codebase, git history, and real benchmark/test outputs**:
- Flag **unsubstantiated superlatives** (*"fastest"*, *"10x"*, *"production-ready"*, *"zero overhead"*) unless backed by reproducible numbers.
- Flag **missing caveats** (hardware used, sample size, cold vs. warm cache, missing streaming/edge cases, cherry-picked baselines).
- Flag **obvious counter-examples** (e.g., an existing OSS tool that already solves it, or an architectural limitation a senior engineer will spot in 10 seconds).

Present the roast bluntly in 3–6 bullet points: **Claim → What engineers will call out → Fix or cut**.

## Step 2: Strip AI Slop (`unslop`)

Rewrite the draft removing every AI tell:
- Delete filler openers (*"In today's fast-paced..."*, *"I'm excited to share..."*, *"Here's why it matters"*).
- Ban AI vocabulary (*delve, crucial, leverage, seamless, robust, tapestry, unlock, game-changer, revolutionize, elevate, landscape, additionally*).
- Avoid repetitive `Not X, it's Y` / `It's not about X — it's about Y` structures and emoji-bullet spam.
- Prefer short declarative sentences, concrete numbers, and honest tradeoffs (honesty builds way more credibility than hype).

## Output

1. **Roast findings** (what would get called out and why — backed by code/evidence).
2. **Clean draft** ready for the user to copy and post themselves.
