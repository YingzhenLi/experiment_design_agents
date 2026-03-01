# Project Glossary

Shared terminology and definitions used across all teams. All agents should reference this file for consistent usage of terms.

**Last Updated:** 2026-03-01

---

## Platform Compatibility

These agent files are **platform-agnostic**. They are designed to be loaded as agent instructions by any AI coding assistant (Claude Code, GPT Codex, Gemini Antigravity, or similar). The YAML frontmatter fields have the following platform-independent meanings:

| Field | Meaning | Notes |
|-------|---------|-------|
| `name` | Agent identifier used in file-based communication (e.g., `math-gpt-to-math-lead-...`) | Must be unique across the project. **Uses hyphens** (e.g., `research-lead`, `math-gpt`) for universal platform compatibility (required by Google Antigravity, compatible with Claude Code and GPT Codex) |
| `description` | One-line summary of the agent's expertise and responsibilities | For display and context loading |
| `tools` | Required capabilities: `Read` (read files), `Write` (write files), `Grep` (search file contents), `Glob` (search for files by pattern) | Map to the equivalent tool/API on your platform |
| `model` | Preferred LLM model. `inherit` = use the caller's/orchestrator's model. Specific names (e.g., `gpt-5.2`, `gemini-3-flash`) are defaults that can be overridden in `user_brief.md` | The orchestrating platform should honour this or map to the closest available equivalent |
| `goal` | The agent's success criterion — what "done" looks like | Used for context priming |
| `role` | Agent's function within the team hierarchy (`specialist`, `team_lead`, or a free-text description for PI) | Determines workflow and access patterns |

---

## General Terms

| Term | Definition | Context |
|------|-----------|---------|
| PI | Principal Investigator; the `research-lead` agent who coordinates across all teams | Project-wide |
| Brief | The user's research direction document (`user_brief.md`) | Project-wide |
| Checkpoint | A reviewer gate set by the team lead; work cannot proceed past it until the reviewer clears | All teams |
| Handoff | Transfer of output from one team/agent to another with defined format and location | Cross-team |
| Escalation | Formal request for higher-authority resolution (specialist → lead → PI → user) | Conflict resolution |
| Work package | A structured task assignment document from the PI to a team lead, filed in `communications/` | Cross-team |

---

## Project Lifecycle Terms

| Term | Definition | Context |
|------|-----------|---------|
| Pre-Phase-0 | The step before Phase 0 where the research-lead asks the user two questions: project mode and deliverable format | Every project |
| Phase 0 | Planning and clarification phase: research-lead reads the brief, proposes team composition, confirms scope | Every project |
| Phase 1 | Math team execution: derivations, proofs, propositions | Math-heavy projects |
| Phase 2 | Coding team execution: implementation, experiments, results | Code-heavy projects |
| Phase 3 | Synthesis phase: paper, report, demo, or other deliverable | Full deliverable mode |
| Project mode | User-selected scope declared at Pre-Phase-0: **POC**, **Internal report**, or **Full deliverable** | Every project |
| POC mode | Proof-of-concept mode — only core protocols activate; minimal documentation overhead | Pre-Phase-0 |
| Internal report mode | Partial protocol set; suitable for team-internal writeups | Pre-Phase-0 |
| Full deliverable mode | All protocols activate; suitable for papers, external reports, public demos | Pre-Phase-0 |
| Deliverable format | The output format chosen at Pre-Phase-0: e.g., LaTeX/PDF paper, interactive HTML demo, technical report | Pre-Phase-0 |

---

## PI Communication Protocol Terms

| Term | Definition | Context |
|------|-----------|---------|
| Suggestion | Default PI input (no marker). The research-lead writes an interpretation, waits for PI confirmation, then executes | PI ↔ research-lead |
| Interpretation check | The research-lead's written response to a suggestion, stating concretely what will change, what will not change, and any retained elements requiring explicit PI approval | PI ↔ research-lead |
| COMMAND | PI input prefixed with `COMMAND:`. Implemented exactly as stated — no additions, no alternatives, no judgment overlaid. Research-lead repeats the command verbatim before executing | PI ↔ research-lead |
| Question document | A document filed in `user_comms/` containing questions the research-lead has prepared for the PI | PI ↔ research-lead |
| `_answered.md` | Naming convention for a question document after PI answers have been recorded and verified. Authoritative record of that Q&A exchange | `user_comms/` |
| Path A | PI edits the question document directly, then notifies the research-lead | Question documents |
| Path B | PI answers in chat; research-lead transcribes the answers, asks PI to verify, then renames the file | Question documents |
| Session opt-out | PI may say "skip verification for this session" to waive Path B verification for the remainder of the session only; resets at next session start | Question documents |

---

## File & Directory Terms

| Term | Definition | Location |
|------|-----------|---------|
| `user_brief.md` | The user's research brief — direction, scope, constraints, deliverables | `workspace/current/` |
| `project_status.md` | Live dashboard updated by the research-lead at each phase transition | `workspace/current/` |
| `full_trace.md` | Complete audit log of all decisions, handoffs, and escalations | `workspace/current/audit/` |
| `user_comms/` | Directory for PI-facing question documents (question docs, feedback records) | `workspace/current/` |
| `communications/` | Directory for inter-team work packages and handoff documents | `workspace/current/` |
| `math_agents/comms/` | Math team internal outputs (derivations, proofs, step files) | `workspace/current/` |
| `coding_agents/comms/` | Coding team internal outputs (design docs, experiment summaries) | `workspace/current/` |
| Protocol file | A `.md` file in `system/protocols/` defining a process rule or verification procedure | `system/protocols/` |

---

## Design Terms

| Term | Definition | Context |
|------|-----------|---------|
| Design tokens | Standardised values for colors, fonts, spacing, and dimensions defined in `design-tokens-template.md` | Design team |
| Publication-ready math document | A math output document meeting the standard required for inclusion in the final deliverable (paper appendix, demo annotation, etc.); previously called "appendix-ready document" | Math ↔ Design handoff |

---

## Mathematical Terms

| Term | Definition | Context |
|------|-----------|---------|
| [Add project-specific math terms as they arise] | | |

## Technical Terms

| Term | Definition | Context |
|------|-----------|---------|
| [Add project-specific technical terms as they arise] | | |

---

## Changelog

| Date | Change |
|------|--------|
| 2026-03-01 | Added Project Lifecycle Terms, PI Communication Protocol Terms, File & Directory Terms sections. Updated Design Terms (renamed "appendix-ready" → "publication-ready math document"). Updated Last Updated date. |
| 2026-02-16 | Updated `name` field to use hyphens (e.g., `research-lead`) for universal platform compatibility. Tested successfully on Claude Code, GPT Codex, and Google Antigravity |
| 2026-02-14 | Initial glossary created with structural terms |
