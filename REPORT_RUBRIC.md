# Normal People App Report (Rubric Format)

## 1) Problem Statement
Families often miss the chance to preserve elders' stories in time. Existing tools are either too generic (notes/photos apps) or too high-friction for in-the-moment capture. The project goal is to make memory capture fast enough to use in real life, especially during meaningful family events (for this project: summer 2026 Asia trip context).

## 2) Objective
Build a usable iOS MVP that enables one-person capture of one elder's memories across core modalities, with a local-first data architecture and a clear path to searchable retrieval.

## 3) Methods and Technical Approach
- Platform: iOS native app
- Stack: Swift, SwiftUI, SwiftData
- Architecture: layered folder design (`App`, `Models`, `Views`, `Services`, `Resources`, `Widgets`)
- Data model entities: `Subject`, `Session`, `Response`, `Media`, `Tag`, `PromptTemplate`, `EngineState`
- Prompt taxonomy seeded from bundled JSON (`Resources/prompts.json`)
- Capture services implemented for audio/text workflows

## 4) Implementation Scope Completed
### Milestone 0 (completed)
- Xcode project and repository scaffolding established
- SwiftData model container and schema classes created
- Core planning context documented in repository

### Milestone 1 (completed)
- App shell/navigation implemented
- Onboarding flow added
- Prompt seed loading wired
- Core schema and initial persistence paths in place

### Milestone 2 (completed)
- Home capture-first UX implemented
- Audio capture flow implemented
- Text capture flow implemented
- Post-capture and response detail flows added
- Shortcut/widget routing scaffolding added for fast entry paths

## 5) Results to Date
- Project compiles with current milestone codebase
- Repository includes a coherent, runnable foundation for capture-first usage
- Core user story now possible: quickly capture and revisit elder responses

## 6) Python Usage
There is no Python runtime code in this app. This is intentional for the current milestone:
- Native iOS app logic is fully Swift-based
- No backend service is part of v1 scope

Possible future Python use (tooling only, not app runtime):
- prompt content preprocessing/validation
- export verification scripts
- offline transcript quality analysis

## 7) Impact and Relevance
This app has strong social relevance because it encourages younger people to spend active, intentional time with elders while preserving personal and cultural history.

Potential impact areas:
- Better intergenerational communication
- Reduced regret from unrecorded stories
- Preservation of language, migration history, and family identity
- Improved quality of family memory archives versus scattered media

## 8) Why It Could Become Newsworthy
The project sits at the intersection of emotional need and practical technology:
- A relatable social problem (families feeling disconnected)
- A clear behavioral shift (prompting youth to ask deeper questions and spend more time with elders)
- A positive technology narrative (AI-era tools used for care, memory, and culture)

With real usage examples, this could attract coverage in education, local community news, and technology-for-good stories.

## 9) Limitations and Risks
- Full real-device validation still needed for some recording behaviors
- Milestones 3+ (photo/scan/video/custom themes, advanced retrieval) not yet complete
- Impact claims currently based on product rationale; formal user study not yet conducted

## 10) Next Steps
- Complete M3 features to broaden capture modalities
- Conduct device-level usability validation
- Prepare demo script and GitHub release notes for final evaluation

