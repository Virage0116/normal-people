# Build Plan

MVP broken into 7 milestones, each sized to hand to Claude Code (or a contractor) in one go. Linhang reviews + tests at the end of each.

Forcing function: **summer 2026 Asia trip.** Milestones 1 to 6 are required for the trip. Milestone 7 (export bundle) can ship just before or shortly after the trip.

Stack is committed: **iOS, Swift, SwiftUI, SwiftData.** See `tech_stack.md`.

---

## Milestone 0 , Xcode project + SwiftData scaffolding + CLAUDE.md
**Goal:** an empty but real Xcode project that builds, runs, persists, and is documented for Claude Code to pick up from here.

- Create the Xcode project (single iOS app target, iOS 17+, Swift, SwiftUI).
- Folder structure: `App/`, `Models/`, `Views/`, `Services/`, `Resources/`.
- Set up a `ModelContainer` with SwiftData.
- Define empty `@Model` classes for: Subject, Session, Response, Media, Tag, PromptTemplate, EngineState (fields per `data_model.md`).
- Enable CloudKit capability on the target (private database). Wire the SwiftData ↔ CloudKit integration but do not test sync yet.
- App launches to a placeholder Home view that reads + writes a sample Subject from SwiftData and prints success.
- Set deployment target to iOS 17+. Configure file protection class to `complete` on the data store.
- Bundle the prompt taxonomy as a JSON resource (just the structure, content fills in Milestone 4).
- **Generate `CLAUDE.md` at the repo root.** Should include: project one liner from `vision.md`, committed stack from `tech_stack.md`, file/folder layout, where the data model lives, where prompt JSON lives, naming conventions, the no hyphens preference, the v1 vs v1.5 split, and "always read the relevant `*.md` planning docs before changing behavior."
- Commit to git. TestFlight provisioning configured.

**Done when:** project builds clean, runs on a real iPhone, persists a Subject row across app restart, and `CLAUDE.md` is in place so Claude Code has context for Milestone 1 onward.

---

## Milestone 1 , App shell + onboarding + data model
**Goal:** the app launches, capturer sets up the subject, schema is in place.

- App skeleton with home / settings tabs.
- Onboarding flow: capturer creates Subject (display name, relation, birth year, language, sensitivities).
- Persistence: Subject, Session, Response, Media, Tag, PromptTemplate tables created.
- Ship the prompt taxonomy as bundled JSON, loaded into PromptTemplate on first launch.
- Settings screen with placeholder for iCloud, privacy, export.

**Done when:** can launch, onboard, see "no captures yet" home screen, schema verified.

---

## Milestone 2 , Capture now (no prompt required) + audio + text
**Goal:** the app's primary action works. Capturer hits one button and is recording in two seconds. They can also type their own question and capture the answer.

- Home screen v1: header, big **CAPTURE NOW** button (defaults to audio), inline composer, recent captures strip. No engine drawer yet.
- Audio capture flow: AVFoundation `AVAudioRecorder`, big record + stop, live waveform, background recording allowed.
- Text capture flow: composer or post capture text field saves a text Response.
- "Ask my own" path: type or dictate a question, immediately capture audio with the question shown as the prompt.
- Post capture screen: optional one line note, theme tag (skip allowed), people tag (skip allowed), save.
- Recent captures strip: last 5 thumbnails, tap to view / play / edit tags.
- iOS Lock Screen widget + Apple Shortcuts entry: "start audio capture in Normal People."
- Optional Action Button binding instructions in settings.

**Done when:** Linhang can hit the home button + record a 60 sec voice memo in under 5 seconds total, no prompt required. Can also type "ask Mom about Paris," capture answer, and find it again later.

---

## Milestone 3 , Photo, scan, video, custom themes
**Goal:** all five modalities work. Custom themes are first class.

- Photo: camera UI, save, attach to Response. Optional simultaneous audio narration.
- Scan: VisionKit `VNDocumentCameraViewController`, multi page album scanning.
- Video: capture, save, playback. Cap 30 min single clip; auto chunk after.
- Original file preservation rule enforced: never recompress.
- Modality wheel on long press of CAPTURE NOW.
- **Custom themes:**
  - "+ new theme" entry on home + via the inline composer (auto detect "I'm taking Mom to..." → offer to make a theme).
  - Theme view: name, optional active window dates, captures under it, capturer authored prompts.
  - Active theme chips on home, sorted by recency.
  - Post capture theme tag defaults to most recently active custom theme.
- Capturer authored prompts: stored as `PromptTemplate(isUserAuthored = true)`, attachable to a custom theme.

**Done when:** Linhang can create a "Paris trip with Mom" theme, capture 5 mixed modality items under it across a week, and see them all grouped in the theme view.

---

## Milestone 4 , Engine drawer ("need an idea?") + cold start
**Goal:** the secondary inspiration surface works. Cold start onboarding feels good even with an empty corpus.

- Implement EngineState table.
- Cold start logic: first 14 days, the "need an idea?" drawer is **expanded by default**, shows curated taxonomy prompts filtered by `culturalContext`.
- Steady state scoring: theme balance, modality balance, recency suppression, depth pacing. Drawer collapses after 14 days or 5 captures (whichever first).
- Custom theme boost: when a custom theme has an active window, drawer auto generates suggestions mixing built in templates with the theme label.
- Swap button on every prompt: tap (same theme), long press (depth), swipe (theme).
- Mood check before deep prompts only.
- Manual taxonomy browser ("browse the full library") accessible from the drawer.
- Skip without penalty.
- Notification: one daily nudge max, easy to silence.

**Done when:** opening "need an idea?" shows 3 to 5 contextually picked prompts; swapping works; deep prompts only surface under correct conditions; cold start day 1 feels populated even with zero captures.

---

## Milestone 5 , Transcription + manual people tagging + search
**Goal:** every audio/video clip gets a searchable transcript. Capturer can tag who is in each clip by hand.

- Apple Speech framework, on device only, background task via BGTaskScheduler.
- Transcript editing screen (capturer can fix obvious errors).
- Manual face/person tagging: post capture screen shows detected face thumbnails, capturer taps "this is Mom" / "this is Aunt Lin" / "skip."
- Person Tag table populated.
- In app full text search across transcripts, notes, tags.
- **Auto face recognition is v1.5, not this milestone.** Schema is ready, just not wired.

**Done when:** capturer can search "village" and find every clip mentioning it; can filter by "Mom only".

---

## Milestone 6 , iCloud sync + privacy hardening
**Goal:** corpus survives a phone change. Privacy defaults are tight.

- CloudKit private database wiring (SwiftData ↔ CloudKit).
- Sync zone setup, asset upload for media.
- Settings toggle to disable sync (local only mode).
- iOS file protection class set to Complete.
- Optional Face ID lock on app open.
- Just in time permissions (no upfront grant walls).
- Soft delete + 30 day grace.

**Done when:** factory reset a test phone, restore from same Apple ID, all captures present and playable.

---

## Milestone 7 , Export bundle + legacy mode
**Goal:** capturer can hand the corpus to family. Legacy mode is wired for if the elder passes.

- One tap export: zip with `media/`, `index.json`, `transcripts/`, `README.md`.
- Optional passphrase encryption on the zip.
- Settings → "After ___ is gone" panel: heir Apple IDs, post passing preferences.
- Legacy mode toggle + remembering view + final export prompt.
- "Burn it all" full delete with two confirmations.

**Done when:** Linhang exports a real bundle, opens it on a laptop, all media plays from it cleanly without the app.

---

## What is not in this build plan (intentionally)

- Anything related to the agent layer. See `future_agent.md`.
- Multi subject support. v1 = one elder.
- Family sharing / multi capturer. v1 = one capturer.
- Auto face recognition. → v1.5.
- Android / web. Never in v1.
- Push beyond one daily nudge.

## Suggested order of attack
1. Milestone 0 first, before any other commitment.
2. Milestones 1 → 3 in strict order. Capture first capability (M2) and custom themes (M3) are the real heart of the app and should be solid before any engine work.
3. Milestone 5 (transcription + tagging + search) can run partially in parallel with Milestone 4 (engine drawer) once the data model is stable.
4. Milestone 6 must be complete before any real elder data is captured (Asia trip readiness).
5. Milestone 7 can finish post trip if needed, since the corpus is safe in iCloud regardless.

## What "good" looks like for the trip
- Linhang can hand his phone to no one. He just hits CAPTURE NOW the moment Mom starts talking. Two seconds.
- He has a "Asia trip 2026" custom theme created before takeoff. Every capture on the trip auto attaches.
- He never opens the "need an idea?" drawer during the actual trip , the prompts in his head and his Mom's stories are the source.
- Back home, he searches the corpus by transcript and finds every clip mentioning the village, the food, the people.
