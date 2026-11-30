---
name: tweet-expert
description: Write tweets / X posts and threads (and their image cards) for the owner, formatted properly and ready to paste. Use EVERY time a tweet, thread, X post, social post or announcement is requested or drafted, including quick rewrites and "how is this?" reviews. Applies the owner's style preferences from FEEDBACK.md, checks the exact X character count, keeps claims accurate, and logs new feedback so the tweets get better over time.
---

# tweet-expert

**First, read `FEEDBACK.md`.** It holds the owner's preferences learned so far and overrides the defaults below.
**Last, append** any new preference or correction the owner gives (one dated line, newest at the bottom).

## Output format (always)
* Give the finished tweet in a blockquote, ready to paste, with **real line breaks**: a hook line, a blank line,
  1–2 short body lines, a blank line, the link / call to action. No walls of text.
* Under it, one line: `X length: N/280` from `python3 -I scripts/tweetlen.py` (URLs count 23, emoji 2).
  Never ship over 280. Never guess the count.
* A thread is numbered blocks (1/, 2/ …), each under 280, with the hook in the first.
* If an image helps, offer or make a card (see below) and name the file sent.
* Keep commentary to at most 2 short bullets (accuracy caveats, alternatives). The tweet is the product.

## Writing rules
* Hook first: the most concrete, surprising fact in the first line (a number, a named result).
* Concrete over vague: "2·G(23498) = G(46996)" beats "some number theory".
* One idea per line; cut filler ("today today", "I just wanted to say").
* Use 0–2 emoji, only as line anchors (🧮 ✅); 0–2 hashtags at most, at the end, only if asked or clearly useful.
* Plain, confident, not hype. No "groundbreaking", "revolutionary", "solved X" unless literally true.

## Accuracy rules (never break)
* Every number and claim must match the facts in the conversation or the records (PR list, points, merges).
* Pieces are not wholes: a verified step or finite case of an open problem is "a verified piece of an open
  problem", never "solved the open problem". Pending merges are "submitted", not "accepted" or "earned".
* Don't mix categories: if everything is from open problems, don't say "open and known".
* Credit others' work you built on ("building on the community's … proof") when the tweet mentions it.
* No private details (emails, tokens, internal paths). Public handles and public profile links are fine.
* Update stale numbers before reusing an older draft or card (e.g. proof counts).

## Image cards
* `templates/card_simple.html` is the owner's preferred style: dark background, one big headline with a green
  number, one grey subline, up to 3 topics separated by bars, one green badge, the link at the bottom.
  Fill `{{NUMBER}} {{HEADLINE}} {{SUBLINE}} {{TOPICS}} {{BADGE}} {{LINK}}` (TOPICS: `A<span>|</span>B<span>|</span>C`).
* Render: `node scripts/render_card.cjs card.html out.png` (1200×675 at 2×, X large-card size). Look at the PNG
  before sending: nothing cramped, nothing wrapping awkwardly, nothing touching the footer.
* Simple beats busy: the owner asked to drop the code panel and the long list (see FEEDBACK.md).

## Review mode ("how is this?")
Give numbered, specific fixes (typos, missing verb, repetition, missing link, length), then the corrected tweet in
the standard format.
