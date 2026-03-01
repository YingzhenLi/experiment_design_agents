# PI Communication Protocol
**Established:** 2026-03-01
**Authority:** PI decision (confirmed in system reflection session)

---

## Rule 1: Default — Suggestion + Interpretation Check

All PI input without an explicit marker is treated as a **suggestion**.

Before any implementation, the team (research-lead) must:
1. Write a one-paragraph interpretation of what the suggestion means concretely:
   - What will be added, removed, or changed
   - What will NOT change (explicitly stated)
   - Any residual elements that the team proposes to retain (requires explicit PI approval)
2. Wait for PI confirmation or correction
3. Only then execute

**This step cannot be skipped.** If the team is confident they understand the suggestion,
they still write the interpretation — the value is making implicit additions/removals visible
before they happen, not just confirming understanding.

---

## Rule 2: COMMAND — Repeat and Implement

If PI input begins with `COMMAND:`, the team must:

1. **Repeat the command verbatim** in the acknowledgement response
2. Implement exactly as stated — no additions, no retained comparisons, no "useful for context"
   elements, no judgment overlaid on the command

There is no interpretation step for COMMAND. The team does not propose alternatives.
The team does not add elements the command did not ask for.

**Example:** `COMMAND: remove oracle V_TU from the paper`
- Correct: Remove all oracle V_TU sections, propositions, experiments, remarks, and comparisons
- Incorrect: Remove oracle V_TU as primary but retain it as a comparison baseline in E2b

---

## Rule 3: Question Documents — Answers Co-Located

### Scope
This rule applies to question documents filed in `user_comms/`. These are documents
the research-lead has prepared specifically to ask the PI a set of questions (e.g.,
post-project feedback session questionnaires, Phase 0 follow-up questions).

It does not apply to handoff documents, gap statements, assumption registries, or
other documents that happen to contain questions inline.

### Two answer paths

**Path A — PI edits the document directly:**
1. PI edits the question document, writing answers inline beneath each question.
2. PI tells the research-lead: "I've finished editing [filename]."
3. Research-lead reads the document, extracts the answers, and logs them in the
   audit trail.
4. Research-lead renames the file from `<title>.md` to `<title>_answered.md`.

**Path B — PI answers in chat:**
1. PI replies to the research-lead's questions in the conversation.
2. Research-lead transcribes the answers into the question document, beneath each question.
3. Research-lead asks the PI to verify: "I've transcribed your answers. Please confirm
   the file `<title>.md` reflects your intent before I finalise."
4. PI confirms (or corrects). Research-lead renames the file to `<title>_answered.md`.

**Opt-out (session-only):** If the PI says "skip verification for this session", step 3
of Path B is omitted for the remainder of the session. This preference resets at the
start of every new session — it is never stored as a persistent preference.

### File naming
- Before answers recorded: `user_comms/<title>.md`
- After answers recorded and verified: `user_comms/<title>_answered.md`

A file named `_answered.md` is the authoritative record of that Q&A exchange.
Research-lead does not re-ask answered questions in subsequent sessions unless
the PI explicitly requests a re-discussion.

---

## Origin of This Protocol

Established after Phase 3 revision failure:
- PI directed removal of oracle V_TU assumption
- Team interpreted this as "don't make it the star" rather than "eliminate it entirely"
- Team added E2b (oracle vs. ANOVA comparison) and retained oracle LOO-MC remark
- These were not requested and contradicted the PI's intent
- Root cause: no protocol distinguishing "follow exactly" from "evaluate and propose"

---

## Summary

| PI input | Team action |
|---|---|
| No marker (default) | Write interpretation → wait for PI confirmation → execute |
| `COMMAND: ...` | Repeat command verbatim → implement exactly, no additions |
| Question doc (Path A) | PI edits → notifies research-lead → research-lead renames to `_answered.md` |
| Question doc (Path B) | Research-lead transcribes → asks PI to verify → renames to `_answered.md` (unless session opt-out active) |
