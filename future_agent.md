# Future Agent (parking lot, not v1)

Everything here is **explicitly out of v1 scope.** This file exists so ideas do not contaminate the MVP. Revisit after the corpus has months of real material in it.

## North star
A per family agent that represents the elder. A grandchild types or speaks a question. The agent answers in the elder's voice, drawing only from that elder's captured corpus, with citations back to the original media.

## Hard rules for the future agent (set now to avoid drift)
- **Per family.** No cross family training. The agent is built from one elder's corpus and serves that elder's family only.
- **Citations always.** Every answer points to the source clip / response. No untraceable synthesis.
- **No invention.** If the corpus does not cover a topic, the agent says so. It does not improvise as the elder.
- **Voice cloning requires explicit consent.** The capturer (and ideally the elder while alive) must opt in.
- **Corpus is immutable.** The agent reads from the export bundle format described in `privacy_and_storage.md`. It does not write back.
- **Local first if possible.** Run on device or on a family controlled box (Mac mini, NAS) before any cloud option.

## Likely architecture (sketch, will change)
- **Ingest:** read the export bundle (`index.json` + `media/` + `transcripts/`).
- **Indexing:** chunk transcripts, embed with a small open weight embedding model. Persist with citations to media checksums.
- **Retrieval:** vector + keyword hybrid search across the corpus.
- **Generation:** small/medium open weight LLM, prompted with retrieved chunks and a strict "speak as ___ only with cited evidence" system prompt.
- **Voice:** opt in voice cloning trained on the audio corpus. Local model preferred (e.g. on a Mac).
- **Interface:** simple chat. Each answer shows the source clip inline.

## Open questions to answer later
- Which open weight LLM is small enough to run on a family Mac, but capable enough for nuance? (Phi, Llama 3 8B class, smaller fine tunes)
- Is voice cloning desirable, or does it cross a line for some families? Per family choice.
- How do we handle topics the elder felt differently about at different ages? Time tag every chunk?
- What happens when descendants outnumber the corpus? (questions the elder never answered)
- Multi elder agents in one family? (Grandma + Grandpa as separate agents that can be queried side by side.)
- Should the agent ever proactively surface things ("on this day in 2024, Grandma said...")?

## Ideas dropped here so we do not lose them
- **"Conversation with Grandma" mode** , descendant has an open ended chat. Agent answers, with the actual clip playing alongside the answer.
- **Story stitcher** , agent assembles a 5 minute audio story from related clips for a specific theme ("Grandma on her wedding").
- **Memory map** , visualization of every place the elder mentioned, on a map, with source clips pinned.
- **Time machine** , descendant picks a year of the elder's life, agent surfaces everything captured that touches it.
- **Question proposer (back ported to v1.5)** , given the corpus, suggest the prompts that would most fill in the gaps. Could feed back into the prompt engine.
- **Watch app** , one tap "start recording, hands free" from the wrist during an actual conversation. Probably v1.5.
- **Family tree mode** , v2+. Once we add multi subject, the agent can handle "what would Grandma have said about Grandpa?" with both corpora.

## What we should be doing in v1 to make this possible later
- Preserve original media untouched (`isOriginal = true` rule).
- Keep verbatim auto transcripts even when capturer edits a clean copy.
- Tag themes and people consistently (the taxonomy in `task_taxonomy.md`).
- Capture mood and session context (the mood reading + capturerNotes fields).
- Ship the export bundle format early. Even if no agent reads it yet, the format is the contract.
- Resist the urge to "clean up" the elder's words. Ums and pauses are signal.

## What we should explicitly **not** do in v1
- No cloud LLM calls on transcripts.
- No analytics that profile the elder.
- No cross family aggregation, even anonymous.
- No voice cloning experiments. Wait for explicit consent flow.
- No claims to families that an agent is "coming soon" until the architecture is real.
