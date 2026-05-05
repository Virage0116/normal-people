# Tech Stack

**Committed:** iOS only, native **Swift + SwiftUI** with **SwiftData**.

## Why this stack
- First class access to AVFoundation, VisionKit, Speech, PhotosKit, CloudKit. All of these are critical to v1.
- SwiftData + CloudKit gives near zero boilerplate persistence and sync.
- One language end to end. No JavaScript bridge to debug.
- Capture quality and reliability matter more than UI iteration speed; native wins on long video and audio.
- The corpus must outlive the app. Storing originals as files plus a documented JSON export bundle keeps the data portable regardless of framework.

---

## Frameworks (committed)

**UI**
- **SwiftUI**, iOS 17+ minimum.
- **UIKit** only as a thin host where SwiftUI does not yet wrap a needed component (notably `VNDocumentCameraViewController` via `UIViewControllerRepresentable`).

**Persistence**
- **SwiftData** as the primary store.
  - Tradeoff: less mature than Core Data; some migration / predicate edge cases.
  - Mitigation: keep the schema simple in v1, write integration tests around migrations early.
- **Core Data** is the documented fallback if SwiftData hits a hard blocker. SwiftData uses Core Data under the hood, so the migration path exists.

**Audio and video capture**
- **AVFoundation**.
  - `AVCaptureSession` for video.
  - `AVAudioRecorder` for audio.
  - `AVPlayer` / `AVPlayerViewController` for playback.

**Speech to text**
- **Speech framework**, on device only (`requiresOnDeviceRecognition = true`).
- Background transcription via `BGTaskScheduler`.
- Verbatim transcript saved to `Response.autoTranscript`. Capturer edits saved to `Response.textContent`.

**Face detection (manual tagging in v1)**
- **Vision framework**: `VNDetectFaceRectanglesRequest` to surface face thumbnails on the post capture screen so the capturer can tap "this is Mom."
- **Auto recognition (Vision face embeddings + on device classifier) is v1.5.** Schema already supports it (`photoFaceEmbedding`, `voiceEmbedding`, `recognizedPeople`). v1 wires the UI for manual tags only.

**Document scan**
- **VisionKit** `VNDocumentCameraViewController` for multi page album scanning, edge detection, glare correction.
- **Vision** text recognition (`VNRecognizeTextRequest`) for OCR on letters and postcards.

**Photo library access**
- **PhotosKit** with `PHPickerViewController`. No full library permission needed for picking, which keeps the privacy ask small.

**Sync**
- **CloudKit** private database via SwiftData's CloudKit integration.
- Custom zone `NormalPeopleZone` for ordered Session sync.
- Media uploaded as `CKAsset`.
- Single settings toggle disables sync (local only mode).

**Search**
- **SQLite FTS5** via the SwiftData backing store for full text search across transcripts, notes, tags.
- **Core Spotlight** integration as a stretch (system level search from outside the app).

**Background work**
- **BGTaskScheduler** for transcription, OCR, thumbnail generation.

**Notifications**
- **UserNotifications**. One daily nudge cap, easy to silence.

**Encryption / file protection**
- iOS file protection class **NSFileProtectionComplete** on all media and on the SwiftData store.
- Optional **Face ID / Touch ID** lock on app open via **LocalAuthentication**.

**Build / distribution**
- Xcode project, single target.
- SwiftPM for any dependencies. Keep dependencies near zero in v1.
- TestFlight for the cohort during summer 2026 trip prep.
- App Store Connect for release.

---

## Versions and minimums
- **iOS 17+** minimum. Justifies SwiftUI features, SwiftData, on device Speech improvements.
- Test on the actual capturer device and on the elder facing demo device early.

## Languages
- **Swift only.** No Objective C bridging unless a system framework forces it.

## Dependencies policy
- v1 ships with **zero third party dependencies that touch user content.**
- Any future dependency must pass: on device only, no network, no analytics on content. Documented in `privacy_and_storage.md`.

---

## What is stack independent (still true)
- **Data model** in `data_model.md`: SwiftData entities map 1:1 to those tables.
- **Original media** lives as files on disk. Database holds metadata + paths only.
- **Export bundle** (zip with `media/`, `index.json`, `transcripts/`, `README.md`) is a portable format we own. Survives any future rewrite.
- **Prompt taxonomy** ships as JSON in the app bundle, loaded into PromptTemplate on first launch.
