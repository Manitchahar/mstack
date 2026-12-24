---
name: babysit-pr
description: Monitor an open GitHub pull request through CI checks and review comments. Use when the user asks to watch, monitor, or babysit a PR.
---

# Babysit PR

## Waiting Without Polling

Never write custom `sleep` or polling loops. Use one watcher per PR:

- **In T3 Code:** Handle any current failing checks or review comments first, then call `watch_pull_request` and end your turn. Always call `unwatch_pull_request` before handing off, blocking, asking a question, or when no open PR exists.
- **Outside T3 Code:** Run `python3 scripts/pr-wait <pr> [--repo owner/name] [--until ready|green|any-change]` from this skill's directory (on Windows, use `python` instead of `python3`). Exit 0 means the requested condition was met or the PR merged. Exit 1 needs attention, and 2 indicates bad input or another watcher. Default `ready` checks live merge and review state. It requires no specific bot. Active Greptile and Macroscope checks must pass. Missing required checks or no CI after five polls means CI is unknown.

If a wake needs no action, stay silent. If GraphQL rate limits trigger (`gh api rate_limit --jq .resources.graphql`), fall back to REST (`gh api repos/<owner>/<repo>/pulls/<n>` and `.../commits/<sha>/check-runs`).

## Handling Reviews & CI

- Act only on checks and comments newer than the latest push.
- Verify every bot or reviewer finding against actual code before editing; separate real regressions from CI flakes.
- Advisory bots (e.g., CodeRabbit): fix real bugs they surface, never block readiness on nits. If the user names a bot, the PR is not ready until that bot has reviewed the latest head and its valid findings are fixed. `pr-wait` does not wait for CodeRabbit, so check its latest review directly.
- Monitoring alone does not authorize posting, resolving threads, pushing, or changing PR state. For authorized replies, follow the repo's AI-disclosure policy.
- Keep diffs tight: prove every fix locally before pushing. If review fixes start inflating PR scope meaningfully, stop, unwatch, and check with the user.

## Base Branch & Merge Gate

- Check the actual target branch and latest head before declaring ready. Report conflicts or a stale branch. Only update the branch when authorized.
- If another PR makes this PR obsolete, unwatch, report it, and ask before closing.
- **Never merge unless explicitly instructed to merge.** Otherwise unwatch and report live PR URL, head SHA, CI status, and comments posted.
