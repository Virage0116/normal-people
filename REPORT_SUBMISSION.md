# Normal People Project Report (Submission Version)

## What this app is
Normal People is an iOS app designed to help younger family members capture stories, memories, and voice from elders before those moments are gone. The core idea is speed: one tap to start recording, then organize and find memories later.

## Current build status
This repository currently implements Milestone 0 to Milestone 2:
- **M0:** iOS project setup, architecture, SwiftData scaffolding, planning docs integration
- **M1:** app shell, onboarding, data model wiring, prompt seeding
- **M2:** usable capture experience for audio and text, post-capture flow, recent items, and external launch paths (shortcuts/widget routing)

## Tech approach
- Native iOS stack: **Swift + SwiftUI + SwiftData**
- Service-oriented app structure (`App`, `Models`, `Views`, `Services`, `Resources`)
- Local-first capture and storage design, with iCloud/CloudKit planned in later milestones

## Python usage
There is **no Python runtime code** in the current app. This is intentional:
- The app is fully native iOS and built with Apple frameworks.
- v1 scope avoids backend complexity and cross-language bridges.

Python can still be useful as optional tooling (outside app runtime), such as:
- prompt JSON generation/validation scripts
- export validation scripts
- offline transcript QA workflows

## Why this app matters (social impact)
This project addresses a real emotional and cultural gap: families often wait too long to record elders' stories, then regret what was lost. The app lowers friction so capture can happen in ordinary moments, not just formal interviews.

Potential impact:
- Increases meaningful time spent between young people and elders
- Preserves oral history, language, and identity that are often lost across generations
- Encourages active listening through prompts and themed sessions
- Creates a searchable family memory archive rather than scattered media files

## Why this could become newsworthy
This app has strong "human impact + tech" story potential:
- It focuses on intergenerational connection, a widely relatable topic
- It reframes AI-era product design toward family care and cultural memory
- It aligns with social concerns around loneliness and disconnected families
- It can produce visible, emotional outcomes: young people asking elders deeper questions and preserving stories that would otherwise disappear

If adopted in schools, community centers, or immigrant communities, the app could attract local and national coverage as a practical example of technology improving family relationships.

## Next steps
- Complete M3 features (photo, scan, video, custom themes)
- Validate on real device for recording and background capture behavior
- Prepare GitHub release notes and demo flow for evaluation

