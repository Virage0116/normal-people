# Capture Flows

Design rule: **the phone gets out of the way as fast as possible.** Every flow has a "1 tap to record, large stop button" mode. The capturer holds the phone; the elder responds; the AI sorts out who is who afterward.

## Design rule: capture first, prompt second

In real life, **most captures will be custom or random.** Mom says something amazing in the kitchen and the capturer needs to be recording in two seconds. The capturer's own questions ("ask Mom about Paris") matter more than algorithmic suggestions. The taxonomy and engine are the **inspiration drawer**, not the front door.

The home screen and capture flow are designed around three modes, in priority order:
1. **Capture now** , hit record, no prompt required. Tag and describe later.
2. **Ask my own** , capturer types or dictates a question and immediately captures the answer. Optionally save the question as a reusable prompt under a custom theme.
3. **Need an idea** , collapsed drawer of engine suggested prompts (the taxonomy + adaptive engine).

## Home screen layout

```
┌─────────────────────────────────────────┐
│  Mom · last captured 3 days ago         │  ← header
├─────────────────────────────────────────┤
│                                         │
│         [ ● CAPTURE NOW ]               │  ← big primary, defaults to audio
│       hold for video/photo/scan/text    │
│                                         │
├─────────────────────────────────────────┤
│  What's happening, or what do you       │  ← inline composer
│  want to ask?                           │
│  ┌─────────────────────────────────┐    │
│  │ "I'm taking Mom to Paris..."    │ 🎙 │
│  └─────────────────────────────────┘    │
├─────────────────────────────────────────┤
│  Active themes                          │
│  [Paris trip · 2 caps · ends Sat]       │  ← chip
│  [Cleaning out old house · 5 caps]      │  ← chip
│  [+ new theme]                          │
├─────────────────────────────────────────┤
│  Recent                                 │
│  [thumb][thumb][thumb][thumb][thumb]    │  ← scroll
├─────────────────────────────────────────┤
│  ▸ Need an idea?  (3 prompts)           │  ← collapsed engine drawer
└─────────────────────────────────────────┘
```

## Mode 1: Capture now (the dominant path)

Goal: from "Mom is talking right now" to "I am recording" in two seconds.

1. Tap the big **CAPTURE NOW** button on home. Default modality is audio (most flexible, lowest friction).
2. Recording starts immediately. Big timer + waveform. Big stop button.
3. Tap stop.
4. **Post capture screen** , minimal, optional:
   - One line "what was this about?" (voice dictated by default)
   - Theme tag suggestion: latest active custom theme is pre selected. Capturer can pick a built in theme, type a new custom theme, or skip.
   - People tags (manual in v1)
   - Save → done.
5. Skip the post capture screen entirely with one tap. The recording is saved untagged. It still works in search via transcript. Tagging can be done later from the recent strip.

**Hold to switch modality**
- Long press the CAPTURE NOW button → modality wheel (audio · video · photo · scan · text). Release on choice.

**Lock screen / quick paths (for the two second case)**
- iOS Lock Screen widget: "start audio capture in Normal People."
- Apple Shortcuts: "Hey Siri, start a Normal People capture."
- Action Button (iPhone 15 Pro+) bindable to start audio capture.
- Apple Watch app (post v1, listed in `future_agent.md`).

## Mode 2: Ask my own (the second most common path)

Goal: capturer has a specific question they want to ask the elder, the taxonomy does not have it.

1. On home, tap the inline composer or just start typing.
2. Detect intent:
   - Starts with a question word ("what / when / how / did / does / would / is / are / tell me / ask...") → treat as a one off prompt.
   - Sounds situational ("I'm taking Mom to..." / "we just got back from...") → offer "make this a theme" pill above the composer.
3. **Question path:** tap "ask now" → capture flow opens with the typed question shown as the prompt. Optionally check "save this question for later" (stored as a `PromptTemplate(isUserAuthored=true)`, attachable to a custom theme).
4. **Situation path:** tap "make a theme" → one screen create flow: name the theme, optional active window dates, optional starting prompts. Theme appears as an active chip on home.

**Voice composer**
- Mic icon in the composer. Capturer can speak the question or situation. Useful when in the car about to walk in.

## Mode 3: Need an idea (the drawer)

Goal: when capturer wants help, not when they have their own thing.

- Collapsed by default. Shows count: "Need an idea? (3 prompts)".
- Expanded: 3 to 5 engine picked prompts, filtered by cultural context, mood, depth pacing, theme balance. Same scoring rules as before, but **demoted to a secondary surface.**
- Each prompt has the swap button (↻) , tap to swap, long press for depth, swipe to swap theme.
- "Browse the full library" link → taxonomy view, searchable by theme + depth + modality.
- Cold start exception: for the first 14 days, the drawer is **expanded by default** since the corpus is empty and capturer benefits from inspiration. After 14 days or 5 captures (whichever first), it collapses.

## Custom themes are first class

- Active theme chips live above the engine drawer. Active = within their `activeFrom` / `activeUntil` window.
- Tapping a chip opens the theme view: all captures under it, plus suggested + capturer authored prompts under it, plus an "add capture to this theme" big button.
- The post capture theme tag suggestion **defaults to the most recently active custom theme** if one exists. So during a Paris trip, every capture auto attaches unless the capturer changes it.
- Themes can be created from three places: home composer, "+ new theme" chip, post capture theme picker.

## The "two person" reality, restated

- Capturer holds the phone. Elder responds. AI sorts who is who later (v1.5 auto, v1 manual).
- Capture now means the phone can be face down on the table recording audio for an hour during a meal. No prompt screen needed. The elder never sees a prompt; the capturer might be reading the question aloud from memory.
- For situations where the capturer does want the elder to read the prompt themselves (rare), there is a "show prompt big" action on the prompt screen that fills the screen with the question in large font.

## Modality flows

### Text
Use case: a quick saying, a name, a date, a one liner reply.

1. Prompt shown large at top.
2. Big text field. Voice dictation button visible.
3. Save. Done.

UX notes:
- Suggest "ask out loud and type her words" vs "type your own summary." Default is direct quote.
- 200 char soft limit nudge to keep text answers tight.

### Audio
Use case: 60 sec memos to 30 min recorded conversations.

1. Prompt shown.
2. Single big red record button. Tap to start, tap to stop. That is it.
3. Live waveform while recording. Live timer.
4. After stop: playback scrubber, optional re record, save.
5. On save, transcription kicks off in background using Apple Speech (on device).

UX notes:
- "Hands free mode" toggle: tap once, screen dims, no further interaction needed until done. Stop with voice command "stop recording" or by tapping screen anywhere.
- Background recording allowed. Phone screen can be off.
- If a call comes in, recording auto pauses and resumes.

### Photo
Use case: capture a meaningful object, view, or moment, paired with audio of the elder describing it.

1. Prompt shown.
2. Native camera UI with one extra button: **"talk about it"** (records audio while photo is being framed).
3. Snap photo. Audio (if used) finishes when capturer taps stop.
4. Both photo and audio are attached to the same Response.
5. Auto pulls EXIF and offers to add the photo's location to metadata.

UX notes:
- Burst mode allowed; capturer picks the keeper.
- One tap "use a photo from camera roll" alternative for prompts like "find the photo of your wedding day."

### Scan (old photo / document)
Use case: a session sitting with an old album.

1. Prompt: "Open an album with Mom and start scanning."
2. Auto edge detection (VisionKit `VNDocumentCameraViewController`).
3. Continuous scan mode: capturer keeps placing photos, app keeps capturing.
4. After scan batch ends, capturer can tap each scan to add a one line caption (or record audio of Mom describing it).
5. All scans grouped under one Session, but each scan is its own Response.

UX notes:
- Glare and curl correction handled by VisionKit.
- Original full resolution scan stored. Preview thumbnail derived.
- Optional: OCR pass on letters/postcards using Vision text recognition.

### Video
Use case: shared activity, recorded conversation, anything where motion + voice matters.

1. Prompt with suggested setup ("set the phone leaning on a cup at the kitchen table").
2. Camera UI with optional **"angle helper"**: app suggests landscape, shows a level, suggests not pointing into a window (light check).
3. Tap record. Big visible timer.
4. Stop with one tap (or voice command "stop recording" if hands free is on).
5. Playback, optional re record, save.
6. Transcription runs in background.

UX notes:
- Default to 1080p, not 4K, for storage sanity. Original resolution is configurable in settings up to device max.
- Up to 30 min single clip without prompting. After 30 min, app asks "still going? save and start a new clip?" (avoids one giant unmanageable file).
- Mic gain optimized for ambient room voice, not phone close talk.

---

## Special flows

### Session mode (anchor sessions)
For shared activity prompts (cooking together, photo album session). The app:
- Stays in a persistent session screen.
- Lets the capturer add multiple Responses (photo + audio + scan) under one Session without going back to home.
- Has a single "wrap up" button at the end that saves the session as one anchor unit.

### Hands free / table mode
- Toggleable on Audio and Video flows.
- Once started, no taps needed.
- Stops on voice command, screen tap, or Apple Watch tap (post v1 Watch app, listed in future_agent.md).

### Save for offline
- Some prompts get saved as "I will ask Mom this in person."
- App generates a PDF / one page printable card the capturer can carry.

### Edit and consent flow
- Capturer can re listen and trim clips before save (top and tail only, no internal edits).
- Capturer can mark a Response **isPrivate** at any time. Private responses do not appear in default search, are excluded from default exports, but are not deleted.
- Capturer can hard delete. Hard delete removes media and metadata after a 30 day soft delete grace period.

---

## Accessibility

- Large text mode propagates throughout.
- High contrast mode for the elder facing prompts (when capturer turns the phone around).
- Voice dictation everywhere typing is required.
- VoiceOver labels on every button.
- Haptic confirmation on record start/stop (capturer often is not looking at the screen).
