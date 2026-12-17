---
name: babysit-pr
description: Monitor an open GitHub pull request through CI checks and review comments. Use when the user asks to watch, monitor, or babysit a PR.
---

# Babysit PR

## Waiting Without Polling

Never write custom `sleep` or polling loops. Use one watcher per PR:

- **In T3 Code:** Handle any current failing checks or review comments first, then call `watch_pull_request` and end your turn. Always call `unwatch_pull_request` before handing off, blocking, asking a question, or when no open PR exists.
- **Outside T3 Code:** Run `python3 scripts/pr-wait <pr> [--repo owner/name] [--until ready|green|any-change]` from this skill's directory (exit `0` = ready/merged, `1` = needs action, `2` = bad input).

If a wake needs no action, stay silent. If GraphQL rate limits trigger (`gh api rate_limit --jq .resources.graphql`), fall back to REST (`gh api repos/<owner>/<repo>/pulls/<n>` and `.../commits/<sha>/check-runs`).

## Handling Reviews & CI

- Act only on checks and comments newer than the latest push.
- Verify every bot or reviewer finding against actual code before editing; separate real regressions from CI flakes.
- Advisory bots (e.g., CodeRabbit): fix real bugs they surface, never block readiness on nits.
- Follow the target repo's AI-disclosure policy when posting replies. Dismiss false positives with a concise technical reason and resolve the thread.
- Keep diffs tight: prove every fix locally before pushing. If review fixes start inflating PR scope meaningfully, stop, unwatch, and check with the user.

## Base Branch & Merge Gate

- Run `git fetch` and check `origin/main` before declaring ready (`watch_pull_request` alerts on merge conflicts, not `BEHIND`). Rebase if `BEHIND`, `DIRTY`, or if new base commits touch this PR's files.
- If another PR makes this PR obsolete, unwatch, report it, and ask before closing.
- **Never merge unless explicitly instructed to merge.** Otherwise unwatch and report live PR URL, head SHA, CI status, and comments posted.
