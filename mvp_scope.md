# MVP Scope (v1)

**v1 is capture only.** No agent, no synthesized speech, no public sharing. Forcing function: ship by **summer 2026** for Linhang's Asia trip with the elder.

## In scope

**Account model**
- One capturer account.
- One primary subject (the elder). The elder does not log in.

**Capture**
- Text answers
- Audio (60 second to long form)
- Photo (camera + camera roll)
- Document scan (old albums, letters, postcards)
- Video clips and longer recorded conversations

**Prompt engine**
- Adaptive feed across depth (quick, medium, deep), modality, and theme
- Cold start onboarding
- Anti fatigue logic (variety, recency, mood check before deep)
- Holiday and visit triggered surges, not weekly streaks

**Storage and sync**
- Local first storage on the capturer's phone
- iCloud sync (CloudKit private database)
- All material searchable inside the app

**Recognition**
- On device speech transcription (Apple Speech) for audio and video , for in app search
- **Manual** people/face tagging in v1. Capturer taps "this is Mom" on a face/clip.

**Light metadata**
- Theme tagging
- Per session notes ("she was tired today", "kitchen, after lunch")
- Date, location (optional, off by default)

**Export**
- One tap export of all material as a zip: original media + JSON metadata bundle

## Out of scope for v1, planned for v1.5
- **On device subject recognition** (Apple Vision face embeddings + voice embeddings to auto tag who appears in each clip). Schema is built for it from day one (`photoFaceEmbedding`, `voiceEmbedding`, `recognizedPeople` already in the data model). v1 ships with manual tagging only; v1.5 turns on automatic recognition without a data migration.

## Out of scope for v1 (and not v1.5)
- The agent layer (synthesis, answering as the elder, voice cloning)
- Multiple subjects per capturer (Mom + Dad + Grandma)
- Multiple capturers / family sharing on one elder
- Any backend beyond iCloud (no S3, no Postgres, no auth server)
- Public timelines, social, comments, reactions
- Cross capturer collaboration
- Web app, Android app
- Aggressive notifications. One daily nudge maximum, easy to silence.
- Edits to the elder's words (no AI cleanup of "ums", no smoothing)

## Success criteria

**Quantitative**
- 30+ captured responses across at least 3 modalities within 3 months of install
- 100+ captures during the summer 2026 Asia trip with no major data loss
- Zero loss across a phone migration

**Qualitative**
- Capturer reports learning something new on at least half of sessions
- Capturer voluntarily uses the app on a non prompted day at least once a week
- One unprompted moment where the capturer says "I am glad we got this on tape"

## Non goals (stated explicitly so we do not drift)
- Becoming a journaling app for the capturer's own life
- Becoming a family tree / genealogy product
- Becoming a memorial / obituary product
- Becoming a therapy product
