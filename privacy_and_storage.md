# Privacy and Storage

## Principles
- The elder's words and image are **sacred material**. We do not own them, do not analyze them off device beyond what the capturer asked for, and do not monetize them.
- The capturer owns the corpus. They can export it, delete it, or pass it on.
- v1 has **no third party servers**. iCloud is the only cloud, and Apple sees encrypted blobs.
- Defaults are private.

## Where media lives

**On device (primary)**
- App container, sandboxed by iOS.
- Original files at `Documents/Media/{responseId}/original.{ext}`.
- Originals are never resized, recompressed, or deleted by the app.
- Preview / thumbnail copies cached separately for fast UI.

**iCloud (sync, on by default in v1)**
- CloudKit private database, custom zone `NormalPeopleZone`.
- Media uploaded as `CKAsset`. Apple stores it encrypted in transit and at rest.
- iCloud is the recovery layer. If the phone is lost, the next install on the same Apple ID restores everything.
- Single toggle in settings disables iCloud entirely. Local only mode is supported.

**No third party cloud in v1.**
- No S3, no Firebase, no Supabase, no analytics on media content.
- No OpenAI / cloud LLM calls on transcripts in v1.

## Encryption

**At rest**
- iOS file protection class **NSFileProtectionComplete** for all media. Files are unreadable when device is locked.
- SwiftData/SQLite store uses the same protection class.
- Optional capturer side passcode lock on the app itself (Face ID / Touch ID re prompt on cold open).

**In transit**
- All CloudKit traffic over TLS, handled by Apple.
- Capturer's iCloud Advanced Data Protection (if enabled) extends end to end encryption to the CloudKit private database, meaning even Apple cannot read it.

**Recommend in onboarding:** "Turn on Advanced Data Protection in your Apple ID settings for the strongest privacy."

## Permissions

Asked just in time, never up front:
- **Microphone** , at first audio/video capture.
- **Camera** , at first photo/video/scan capture.
- **Photo library** , `PHPickerViewController` is used so we **do not need full library permission** for picking. Full permission only requested if capturer wants automatic photo import (off by default).
- **Speech recognition** , at first transcription request.
- **Notifications** , offered after capturer's third successful capture.
- **Location** , never required. Asked only if capturer turns on geo prompts.

## Search and indexing
- All search is on device. SQLite FTS5 (or Core Spotlight) index over transcripts and notes.
- Transcripts are generated locally via Apple Speech framework, on device only.
- No transcript is sent to a server.

## Export for the family

One tap export bundle:
- A zip file containing:
  - `media/` , every original media file, named by checksum
  - `index.json` , the full corpus schema (Subjects, Sessions, Responses, Tags, transcripts), referencing media by checksum
  - `README.md` , human readable explanation of the bundle
  - `transcripts/` , all transcripts as plain text files for grep ability
- Bundle is opened from the share sheet. AirDrop, save to Files, share to family iCloud Drive folder, etc.
- The format is documented and stable. Future agent layer reads the same bundle as input.
- Bundle can be encrypted with a passphrase on export (recommended).

## What happens if the elder passes

**Soft state in the app**
- Settings has a section: "After ___ is gone." Capturer can pre configure preferences.
- A discreet flag flips the app into **legacy mode**:
  - No more daily prompts.
  - The feed becomes a "remembering ___" view instead.
  - Capturer is prompted to do a final export bundle.

**Inheritance preferences (capturer chooses ahead of time)**
- Designate one or more "heirs" by Apple ID. On legacy mode trigger, the app generates an export bundle and offers to send it to them.
- Apple's **Legacy Contact** for iCloud is the underlying mechanism for the capturer's own data if the capturer themselves passes.
- We do not take custody of any data ourselves. There is no server to inherit from.

**What we never do**
- We never auto delete after a death.
- We never auto post anywhere.
- We never use the corpus for training a generic model. The future agent layer is a per family agent built from that family's own corpus; it never crosses families.

## Deletion

- **Soft delete** (default): Response moves to trash. Hidden from feed and search. Recoverable for 30 days.
- **Hard delete** after 30 days: media files removed, metadata removed, CloudKit asset deleted.
- **Burn it all** option in settings: full corpus delete. Two confirmations. Cannot be undone.

## Sensitive content handling
- Capturer can mark a Response **isPrivate**. Excluded from default search and default export. Still encrypted, still backed up, just not visible by default.
- "Sensitivities" field on Subject (e.g. "do not ask about the war") feeds the prompt engine to filter taxonomy entries.
- Mood gated prompts (regrets, etc.) require explicit unlock per session.

## Telemetry

- v1 has **no analytics on content**. Period.
- Crash reports go to Apple via the standard Apple opt in. We do not have our own crash service in v1.
- Optional anonymous usage telemetry (which prompts get answered most, etc.) is **off by default**, opt in only, and never includes content. Captures only event names like "deep_session_completed".

## Third party SDK policy
- v1 ships with zero third party SDKs that touch user content.
- Any future addition must pass: on device only, no network, no analytics on content. Documented in this file.
