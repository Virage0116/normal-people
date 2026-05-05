# Task Engine Logic

How the app decides what to surface. Designed for **irregular real life cadence**, not a daily streak.

## Where the engine sits in the UX

**The engine is secondary, not primary.** Most real captures will be:
1. **Capture now** , no prompt at all. Capturer hits record because Mom started talking.
2. **Capturer authored** , capturer types or dictates their own question, often under a custom theme ("Paris trip with Mom", "the move", "after Dad died").

The engine's job is to:
- **Cover the cold start.** Day 1 to day 14, the corpus is empty and inspiration matters most.
- **Fill the "need an idea?" drawer** on the home screen, collapsed by default after cold start.
- **Boost active custom themes** by mixing built in prompt templates with the theme label to suggest auto generated prompts ("ask Mom about ___ in Paris").
- **Nudge gently** when the corpus is thin in a theme the capturer clearly cares about, or when a holiday / visit window approaches.

The engine **never owns the home screen.** That space belongs to capture and to the capturer's own questions.

## Inputs the engine considers
- Days since last capture
- Whether the capturer is currently with the elder (proximity heuristic, see below)
- Mood check (last 24h)
- Capturer's available time right now (asked at session open: "1 min, 5 min, 20 min, all afternoon")
- **Subject's cultural context** (Western or Asian Chinese, set during onboarding) , filters PromptTemplate by `culturalContext`. Universal prompts always eligible.
- **Active custom themes** (e.g. "Paris trip with Mom") , boosted in the feed during their active window.
- Theme balance across the existing corpus (which themes are thin)
- Modality balance (have we been all text and no audio?)
- Recency of similar prompts (no repeating a prompt within 60 days unless explicitly retried)
- Depth pacing (do not stack two deep prompts in one session)

## Cold start (day 1 to day 14)

Goal: get a first capture inside 5 minutes, then build confidence.

Sequence:
1. Onboarding asks who the subject is, relationship, age, where they live, language, anything sensitive to avoid.
2. First prompt is always **quick · text · childhood**. Lowest possible friction. ("What was the name of the street you grew up on?")
3. Second session offers a **quick · audio**. Voice in the corpus by day 2 or 3.
4. Within 14 days, the system has surfaced at least one prompt from each of: childhood, family, food, daily life. Heavy themes (regrets, beliefs) stay locked until a deep session has happened or the capturer manually unlocks.
5. After 5 successful captures, the engine starts using the variety + balance logic below.

## Steady state logic

When the capturer opens the "need an idea?" drawer, the engine produces a feed of 3 to 5 prompts. Selection rules in priority order:

1. **Context match.** If proximity = "with elder" and time available is 20+ min, prefer deep / shared activity. If "alone" and time is 1 min, surface text only prompts the capturer can ask later.
2. **Mood gate.** If mood check returns low, suppress regrets, hard family conflict, illness themed prompts. Surface food, daily life, hopes.
3. **Theme balance.** Weight the next pick toward the thinnest theme in the corpus.
4. **Modality balance.** If audio is at < 20% of corpus, lift an audio prompt.
5. **Depth pacing.** No more than one deep prompt per session. After a deep prompt, the next session opens with quick.
6. **Recency suppression.** Any prompt that was answered, skipped, or saw a "not now" in the last 60 days is filtered out unless explicitly retried.
7. **Anchor injection.** Once every ~4 weeks of active use, surface a shared activity prompt (cook together, photo album session). These are flagged "anchor" in the UI: this one is worth the trip.

## Holiday and visit triggers

Memory rule: **engagement is not a weekly streak**. Real action happens during visits and holidays.

- **Calendar awareness:** capturer can mark upcoming visits ("with Mom Nov 22 to Nov 26"). The day before, the engine swaps the feed to visit mode , surfaces shared activity, deep audio, scan sessions.
- **Holiday packs:** Lunar New Year, Thanksgiving, Mother's Day, birthdays surface themed prompts ("ask Mom what Lunar New Year was like in her village").
- **Geo proximity:** if the capturer's phone is at the elder's saved address, lift visit mode automatically. Optional, off by default.
- **Random visit ping:** if the capturer opens the app while at the elder's address, the first thing they see is "you are with Mom right now , here are 3 prompts that work in 5 minutes."

## Variety logic

The engine tracks a **freshness score** per prompt:
- Each prompt has a base score
- Decays slightly each day (older > fresher)
- Penalty if same theme used in last 2 sessions
- Penalty if same modality used in last 2 sessions
- Bonus if it is the thinnest theme in the corpus

Top scoring prompts that pass mood/depth gates surface in the feed.

## Depth pacing

- **Quick prompts** are the default for daily/casual opens.
- **Medium prompts** unlock after 3 quick captures and surface naturally in the feed.
- **Deep prompts** surface only when:
  - mood check is green, AND
  - capturer has indicated 15+ min available, AND
  - last session was not also deep, AND
  - the corpus has at least 5 entries to pull context from.
- After a deep capture, the engine shows a "well done, take a beat" screen and only surfaces quick prompts for the next 24h.

## Mood check

Before any session beyond a single quick prompt, ask the capturer (privately, the elder does not see):

> "Energy in the room right now: low / medium / high?"

- **Low:** food, daily life, hopes, gentle photo prompts. No regrets, no heavy family.
- **Medium:** default mix.
- **High:** unlock deep, advice to descendants, recorded conversation prompts.

The mood reading is logged with the session for future agent context but is never shown to the elder and never exported to family by default.

## Avoiding fatigue

- **Daily nudge cap:** one notification per day max. Easy to silence.
- **Skip without penalty:** a "not today" button on every prompt. No streaks, no guilt.
- **Re prompt cool down:** any prompt skipped or answered hibernates for 60 days minimum.
- **Session length cap:** if a session has run > 30 min, the app gently asks "want to wrap?" and shows a save state.
- **Quiet weeks:** if the capturer has not opened the app in 2 weeks, the next nudge does not say "you have a streak to save." It says "no pressure , next time you see Mom, here is one easy thing."
- **Anti documentary mode:** never more than 3 video prompts surfaced in a 7 day window.
- **Soft ceiling on deep:** at most one deep prompt per 7 days unless capturer manually requests another.

## Quick swap (per prompt)

On any prompt screen, capturer can:
- **Tap swap** (↻) , engine picks the next best prompt in the same theme + depth bucket.
- **Long press swap** , offers "less time" or "more time" variants.
- **Swipe to swap theme** , engine surfaces the freshest prompt from the most under captured theme.
- Swaps are not penalized as skips. Swapped past prompts stay eligible next session.

## Custom themes

- Capturer creates a custom theme any time (e.g. "Paris trip with Mom"). Stored as `Tag(kind: custom)` with optional `activeFrom` / `activeUntil`.
- During an active window, the engine boosts prompts under that custom theme. Boost decays after the window ends.
- Capturer can author their own prompts under the custom theme. Stored as `PromptTemplate(isUserAuthored = true)` linked to the custom theme tag.
- The engine can mix built in prompts with the custom theme label to suggest prompts ("ask Mom about ___ in Paris"). Suggestions are clearly marked as auto generated so capturer can edit before saving.

## Manual override

The feed is a suggestion, not a contract. Capturer can:
- Browse the full taxonomy and pick anything
- Save prompts for later ("for the next visit")
- Mark a prompt as "we already did this offline" with a quick log
- Switch cultural context in settings if they got it wrong on onboarding (no data migration needed; just changes which prompts surface going forward)
