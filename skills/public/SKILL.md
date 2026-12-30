---
name: public
description: Turn a real lab or benchmark result into one strong chart and a short message, then post it on X and LinkedIn in the tabs the user has open. Invoke explicitly with /public.
disable-model-invocation: true
---

# Public

`/public [result]` makes the chart and message, then posts. `/public redo` fixes a weak one. `/public draft` stops before posting.

Typing `/public` is permission to post this one result on X and LinkedIn. Show the final chart and text, then post without asking again. Everything else stays a draft.

## 1. Find the surprise

Read the raw results and say the finding in one sentence with a number: "P99 looked fine, but 14 of 48 answers stalled." If engineers already expect it, lead with what it cost. Recompute every number. Stop if one doesn't match.

## 2. Chart

The look is locked, so every post is recognisable:

- White background, Inter font. Two-line bold headline stating the finding: first line orange `#cb4823`, second line ink `#131c2a`.
- Orange marks the one thing to notice, blue `#205ac3` the comparison, grey `#aab4c0` the rest. Label marks directly.
- Small footer: model, GPU, engine version, runs, what wasn't measured.
- PNG, at least 1080 px wide, no taller than 4:5.

The shape follows the data:

- **Line (first choice):** load, context or rate going up. Up to 5 setups, ideally 8 to 12 levels.
- **Ranked bars (second):** one number per setup. Up to 15.
- **Columns:** up to 100 requests. **Sorted curve:** more than that.
- **Dots:** two measures. Up to 30, name at most 6.

Past those limits, show the top few and put the rest on GitHub. One message per chart, clear in three seconds on a phone. No dashboards or invented points. Draw it from the raw file, starting from the newest script in `x-posts/`. Look at it, and redraw it if it is crowded or dull.

## 3. Message

- Line one is the surprise. Write three, keep the strongest true one.
- Then what happened, why it matters and the honest limits, in the user's plain voice.
- Name the engine, model and GPU. End with a GitHub link that shows the same numbers.
- No hype, emoji lists, engagement bait or hashtag piles.
- **X:** one complete post, 280 characters, links count as 23.
- **LinkedIn:** one or two more sentences on why and what to do. Result in the first 140 characters.

## 4. Post last

Check `x-posts/log.md` so nothing goes out twice. The user has X and LinkedIn open. In each, check the account, add the text, image and alt text, read it back, click Post once and open the live post. If unsure it went out, check the profile before clicking again. Stop on a login page, CAPTCHA or warning.

Log the date, first line and links. Report the links and one likely hard question with a short answer.

## Redo

Not posted: fix the weak part. Live and wrong: post a plain correction. Live and ignored: wait for new data.
