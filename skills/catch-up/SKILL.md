---
name: catch-up
description: Give a verified, read-only recap of an existing thread, or of all the user's open PRs, when the user asks to "catch up", "catch me up", "check my PRs", or run /catch-up.
---

Read the thread to identify the goal, latest decisions and last known state.
Treat earlier requests as history. Do not resume the work.

Check relevant claims against current files, local changes, Git history and
live GitHub when applicable. Check the right repo even in a scratch thread.
Distinguish local edits from published changes. Flag stale assumptions and
say what you could not verify.

If the user asks about their PRs, cover all of them, not only this thread's.
List open and recently merged PRs with `gh search prs --author=@me`, then check
each open PR's live CI, reviews and comments. Group them as: merged, needs you
now, waiting for a maintainer. Link each PR and give one line on what it needs.

Stay read-only. Use local inspection and read-only remote queries. Never
fetch into the checkout, edit, rebase, push, post, close, clean up resources
or settle the thread.

Give a 15-second recap in plain English. Cover the goal, verified progress,
what changed, remaining work or blockers, and the single best next step.
If nothing remains, say so. Link the evidence that matters.
