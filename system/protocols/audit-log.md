# Protocol: Audit Log

Read this file at the start of every task cycle before acting.

## Who Uses This Protocol

All agents.

## Two Files

Every project has two audit files in `workspace/current/audit/`:

- `audit/summary.md` — major events only (phase transitions, approvals, user questions/answers, ANOMALYs, BLOCKEDs)
- `audit/full_trace.md` — every significant agent action

## Entry Format for full_trace.md

Append one line per significant action:

```
[YYYY-MM-DD HH:MM] [AGENT-NAME] [TYPE] <one-line description>
```

Valid types:
- `DECISION` — a significant choice made (phase transition, task assignment, config selection)
- `QUESTION` — a question filed to the user
- `ANSWER` — a user answer received and logged
- `HANDOFF` — output delivered to another team (include file path)
- `ANOMALY` — a flag raised (math mismatch, training failure, citation issue)
- `APPROVAL` — a reviewer approved an output
- `BLOCKED` — a task is blocked and escalated
- `RESOLVED` — a previously blocked or anomalous item is resolved

## Entry Format for summary.md

Append a markdown block for major events:

```markdown
## [YYYY-MM-DD HH:MM] [TYPE]: [Short title]
**Detail:** [1-3 sentences]
**Agent:** [agent-name]
```

Write a summary entry for: every phase transition, every APPROVAL or rejection, every QUESTION asked, every ANSWER received, every ANOMALY raised, every BLOCKED escalation.

## Rules

- Append only — never overwrite or delete entries
- Write to full_trace.md on every significant action
- Write to summary.md only for major events (see list above)
- If audit/ directory does not exist, create it before writing
