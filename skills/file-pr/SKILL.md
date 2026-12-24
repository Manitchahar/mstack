---
name: file-pr
description: Open or create a concise pull request on GitHub. Use when the user asks to file, open, or create a PR.
---

# File PR

Before filing, check whether a PR for this branch already exists (`gh pr view`). Review the local diff against the base branch (usually `origin/main`) to confirm every changed line serves the goal.

## Title & Description

Follow the repository's commit/PR title conventions (inspect recently merged PRs with `gh pr list --state merged --limit 10`) and any `.github/PULL_REQUEST_TEMPLATE*`.

Write a concise title that explains **why the change matters**, not just an internal mechanism:

- Bad: `perf(server): negotiate permessage-deflate on the websocket`
- Good: `perf(server): cut websocket frame size by 70%+ with gzipping`

Open the body with a plain explanation of the problem and the fix — never a file-by-file inventory.

Include a brief **Verification** section showing real proof (command output, before/after behavior, or test run). If no permanent test cleared the repo's bar, write `Tests kept: none` and include the direct proof instead.

## AI Disclosure & Hygiene

- Follow the target repository's `CONTRIBUTING.md` and PR template policy on AI attribution verbatim. If the repo requires AI disclosure, note the human-readable model name and harness (e.g., `Created with <model> in <harness>.`). Never fabricate or hide required disclosure.
- If the repo requires DCO, check that every commit has a `Signed-off-by` line before opening the PR. Sign off only with the user's approval, because it is their legal statement.
- Scan the title, body, diff, and attachments for secrets, local paths, or private details before submitting.

## Creating the PR

- Open a real PR (not a draft) so CI and review bots run.
- If `gh pr create` hits GraphQL rate limits, fall back to REST:
  `gh api repos/<owner>/<repo>/pulls -f title=... -f head=... -f base=... -F body=@<file>`
- Do not post unasked follow-up PR comments. If the user also asked to monitor CI, continue with `babysit-pr`.
- Always report the live PR URL, head SHA, and initial CI status.
