# Data Model

Local first. SwiftData (or Core Data) on device, optional CloudKit private database sync. Designed so the future agent layer can ingest the corpus without migration.

> Recommended: **SwiftData** for v1 (less boilerplate, native CloudKit sync). Fall back to Core Data if SwiftData blockers appear (see tech_stack.md).

## Entity overview

```
Subject 1 ──< Session 1 ──< Response 1 ──< Media
                                       └──< Tag (Theme, Person, Place)
PromptTemplate ──< Response (which prompt was answered)
```

---

## Subject
The elder being captured. v1 = exactly one row.

| Field | Type | Notes |
|---|---|---|
| id | UUID | primary |
| displayName | String | "Mom", "Grandma Yu" |
| givenName | String? | optional, real name |
| birthYear | Int? | for age aware prompts |
| relationToCapturer | Enum | mother, father, grandmother, etc. |
| primaryLanguage | String | BCP 47 tag, drives transcription |
| culturalContext | Enum | `western`, `asian_chinese`. Filters which PromptTemplates surface. Changeable in settings. v1 ships these two only. |
| sensitivities | [String] | "do not ask about the war", free form |
| photoFaceEmbedding | Data? | **v1.5, leave null in v1.** Reserved for Vision face recognition. |
| voiceEmbedding | Data? | **v1.5, leave null in v1.** Reserved for voice recognition. |
| createdAt | Date | |
| updatedAt | Date | |

---

## Session
A single capture sitting. One session can hold many responses (a 30 min photo album session is one session with many photo + audio responses).

| Field | Type | Notes |
|---|---|---|
| id | UUID | primary |
| subjectId | UUID | FK Subject |
| startedAt | Date | |
| endedAt | Date? | |
| location | CLLocation? | optional, off by default |
| moodReading | Enum | low / medium / high / not asked |
| capturerNotes | String? | "kitchen, after lunch, she was tired" |
| context | Enum | with elder / asking elder later / browsing |
| anchor | Bool | flagged anchor session (cook together, etc.) |

---

## Response
One answer to one prompt. Has zero or more attached Media.

| Field | Type | Notes |
|---|---|---|
| id | UUID | primary |
| sessionId | UUID | FK Session |
| subjectId | UUID | denormalized for fast queries |
| promptTemplateId | UUID? | FK if from taxonomy, null if free form |
| customPromptText | String? | if capturer typed their own prompt |
| modality | Enum | text / audio / photo / scan / video |
| textContent | String? | typed answer or transcript edits |
| autoTranscript | String? | Apple Speech output, kept verbatim |
| themes | [Enum] | childhood, family, etc. |
| recognizedPeople | [UUID] | references Tag(person). **v1: populated by manual tagging only.** **v1.5: auto populated by Vision recognition.** |
| sentimentNote | String? | optional, capturer freeform |
| isPrivate | Bool | hide from default search/export |
| createdAt | Date | |

---

## Media
The actual file. One Response can have many Media (e.g. video has both .mov and a thumbnail).

| Field | Type | Notes |
|---|---|---|
| id | UUID | primary |
| responseId | UUID | FK Response |
| kind | Enum | audio, photo, scan, video, thumbnail |
| localFileURL | URL | sandboxed app container |
| cloudKitAssetRef | String? | populated after CloudKit upload |
| mimeType | String | |
| durationSec | Double? | audio/video only |
| width | Int? | image/video |
| height | Int? | image/video |
| fileSizeBytes | Int64 | |
| checksum | String | SHA256, used for dedupe + integrity |
| capturedAt | Date | EXIF if available, else now |
| originalCapturedAt | Date? | for scanned old photos |
| isOriginal | Bool | true = never resized, never recompressed |

> **Hard rule:** isOriginal media is never deleted, never downscaled, never recompressed in v1. The agent layer needs the rawest source we have.

---

## Tag
Polymorphic tagging across people, places, themes.

| Field | Type | Notes |
|---|---|---|
| id | UUID | primary |
| kind | Enum | person, place, theme, custom |
| label | String | "Grandma Yu", "Hong Kong", "regrets", "Paris trip with Mom" |
| faceEmbedding | Data? | only if kind = person. **v1.5, leave null in v1.** Reserved for Vision recognition. |
| placeCoord | CLLocationCoordinate2D? | only if kind = place |
| activeFrom | Date? | only if kind = custom. Start of the boost window for a capturer authored situational theme. |
| activeUntil | Date? | only if kind = custom. End of the boost window. Null = still active until manually archived. |
| createdAt | Date | |

Many to many join: `ResponseTag(responseId, tagId)`.

---

## PromptTemplate
The taxonomy, in the database.

| Field | Type | Notes |
|---|---|---|
| id | UUID | stable, ships in app bundle (or generated for user authored) |
| text | String | the prompt itself |
| depth | Enum | quick / medium / deep |
| modality | Enum | suggested default |
| theme | Enum | one of the 11 built in themes, or null if pinned to a custom theme tag |
| customThemeTagId | UUID? | populated when this prompt is scoped to a custom theme (e.g. "Paris trip with Mom") |
| culturalContext | Enum | `western`, `asian_chinese`, `universal`. Engine filters by Subject.culturalContext. |
| estimatedSeconds | Int | |
| isAnchor | Bool | shared activity flag |
| isHeavy | Bool | gated by mood (regrets, etc.) |
| isUserAuthored | Bool | true if the capturer created this prompt (under a custom theme or as a one off) |
| locale | String | localization key (UI language, separate from culturalContext) |

Read mostly. Updated via app updates, not user writes.

---

## EngineState
Per subject state for the task engine. Not synced (regenerable).

| Field | Type | Notes |
|---|---|---|
| subjectId | UUID | primary |
| lastDeepSessionAt | Date? | |
| lastSessionAt | Date? | |
| recentPromptIds | [UUID] | rolling 60 day window |
| themeCounts | [Theme: Int] | corpus distribution |
| modalityCounts | [Modality: Int] | |
| upcomingVisits | [Date range] | capturer entered |

---

## Sync (CloudKit)

**Goal:** capturer's iCloud is the source of truth across their devices. Apple sees encrypted blobs.

- Sync zone: `private` CloudKit database, custom zone `NormalPeopleZone`.
- Synced entities: Subject, Session, Response, Media, Tag, PromptTemplate user overrides.
- Not synced: EngineState, raw face/voice embeddings (regenerable on each device, kept local for privacy).
- Conflict policy: last writer wins for metadata. Media is content addressed (checksum), so duplicates dedupe naturally.
- Large media uploads as `CKAsset`. Reference by `cloudKitAssetRef`.
- All sync is opt in. Default on for v1, but a single toggle disables it.

## Local file layout
```
AppContainer/
  Library/Application Support/store.sqlite       # SwiftData
  Documents/Media/
    {responseId}/original.{ext}                  # never touched
    {responseId}/preview.{ext}                   # downscaled view copy
```

## Indexes / search
- Full text search index over: Response.textContent, Response.autoTranscript, Response.sentimentNote, Session.capturerNotes, Tag.label.
- Built with SQLite FTS5 via SwiftData backing store, or Core Spotlight integration for OS level search.
- Re indexed on transcript completion.
