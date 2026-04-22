# Audit Log Protocol

Two audit files are maintained by all agents.

## audit/full_trace.md — Every Significant Action

Format: `[YYYY-MM-DD HH:MM] [agent-name] [TYPE] description`

Entry types:

| Type | When to use |
|------|-------------|
| DECISION | A strategy or configuration choice made |
| ACTION | An operation performed (ask, tell, log, plot) |
| ANOMALY | Unexpected result or data issue detected |
| BLOCKED | Agent cannot proceed, waiting for input |
| HANDOFF | Output delivered to another agent |

Example entries:
```
[2025-06-01 09:14] bo-lead DECISION  initial design size set to 8 (10% of budget=80, min 6)
[2025-06-01 09:15] bo-lead ACTION    domain.json written and sent to domain-validator
[2025-06-01 09:16] domain-validator HANDOFF  domain approved, returned to bo-lead
[2025-06-01 11:42] bo-lead ANOMALY  iteration 3 yield=1.2% — outlier, flagged for chemist review
[2025-06-01 11:43] bo-lead BLOCKED  waiting for chemist response on outlier (question_2025-06-01.md)
```

## audit/summary.md — Major Events Only

Record only:
- Phase transitions (Pre-0 complete, Phase 0 approved, Phase 1 start, Phase 2 start)
- Domain approval received
- Stopping rule triggered
- Anomalies raised

## Rules

- Append only — never overwrite or delete entries
- Each agent writes its own entries (do not write on behalf of another agent)
- Entries must be written at the time of the action, not retrospectively
- Timestamps use local time; include timezone offset if relevant (e.g., `2025-06-01 09:14 UTC+1`)
