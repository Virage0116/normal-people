# Normal People App Report

## Project Overview
Normal People is an iOS app focused on quickly capturing an elder's stories and memories before they are lost. The app is designed around fast, low-friction capture and local-first data safety, with optional iCloud sync.

The current repository represents Milestone 0 to Milestone 2 progress:
- Milestone 0: project scaffolding and core architecture
- Milestone 1: app shell, onboarding, and data model setup
- Milestone 2: capture now flow with audio and text capture

## Implemented Features (M0 to M2)
- iOS SwiftUI app project with organized folders (`App`, `Models`, `Views`, `Services`, `Resources`, `Widgets`)
- SwiftData model layer for core entities:
  - `Subject`
  - `Session`
  - `Response`
  - `Media`
  - `Tag`
  - `PromptTemplate`
  - `EngineState`
- App shell and navigation structure:
  - root flow and tabs
  - onboarding flow
  - settings screen
- Prompt taxonomy seed resource:
  - `Resources/prompts.json`
  - seeding logic in service layer
- Capture flows:
  - audio capture with recorder service and capture UI
  - text capture flow
  - post-capture and response detail views
- External trigger support scaffolding:
  - App Intents and capture routing
  - widget support structure

## Architecture Summary
- **UI Layer:** SwiftUI views in `Views/`
- **Domain/Data Layer:** SwiftData models in `Models/`
- **Service Layer:** capture, media, audio, and model container services in `Services/`
- **App Wiring:** app entry, intents, and project capabilities in `App/`
- **Resources:** bundled JSON prompt seed data in `Resources/`

This structure supports incremental milestone delivery while keeping feature code separated by responsibility.

## Build and Runtime Status
- Repository contains a valid Xcode project (`NormalPeople.xcodeproj`).
- Milestone 2 compile issues were addressed and build status was verified in development logs.
- Full end-to-end runtime validation still depends on simulator/runtime installation and real-device checks for mic/background recording behavior.

## Python Code Usage
### Current state
There is currently **no Python code in this repository**. The application implementation is Swift-only, consistent with the committed stack:
- Swift
- SwiftUI
- SwiftData
- Native Apple frameworks (AVFoundation, etc.)

### Why Python is not used in the app runtime
- The app is iOS-native and runs entirely on Apple frameworks.
- No server backend is included in scope for v1.
- No cross-language bridge is needed for current milestones.

### Where Python could be used later (optional, non-runtime)
Even though Python is not part of runtime execution, it can still help the project as tooling:
- content tooling (generate/validate prompt taxonomy JSON)
- data migration or export validation scripts
- transcript quality analysis scripts for offline QA
- test data generation for development builds

In all of these cases, Python would be a development utility, not part of the shipped iOS app binary.

## Next Milestone (M3) Scope
Planned next capabilities include:
- photo capture
- document scan
- video capture
- custom themes

These additions build on the M0 to M2 foundation already present in this repository.

