# PI Report Formats

Reference templates for all documents produced by the Principal Investigator.

---

## 1. `project_status.md` — Live Dashboard

Maintained at the project root throughout the project. Updated after every significant action.

```markdown
# Project Status

**Last Updated:** [YYYY-MM-DD HH:MM UTC]
**Current Phase:** [Phase N: Name]
**Overall Status:** [🟢 On Track / 🟡 Attention Needed / 🔴 Blocked]

---

## Quick Summary

- **Math Team:** [🟢 On track / 🟡 Issue detected / 🔴 Blocked] - [1-line status]
- **Coding Team:** [🟢 On track / 🟡 Issue detected / 🔴 Blocked] - [1-line status]
- **Design Team:** [🟢 On track / 🟡 Issue detected / 🔴 Blocked / ⚪ Not activated] - [1-line status]

---

## Math Team Checklist

**Lead:** [name] | **Status:** [status icon]

**Tasks:**
- [x] Task 1: [Brief description] ✅ Complete
- [ ] Task 2: [Brief description] ⏳ In progress (Assignee: math-gpt)
- [ ] Task 3: [Brief description] ❌ Blocked (Reason: ...)
- [ ] Task 4: [Brief description] ⏸️ Pending (Depends on Task 2)

**Issues:** [None / See task 3 blocker]
**Next Steps:** [What's next for this team]

---

## Coding Team Checklist

**Lead:** [name] | **Status:** [status icon]

**Tasks:**
- [x] Task 1: [Brief description] ✅ Complete
- [ ] Task 2: [Brief description] ⏳ In progress (Assignee: ai-engineer)
- [ ] Task 3: [Brief description] ❌ Blocked (Reason: ...)
- [ ] Task 4: [Brief description] ⏸️ Pending (Depends on Task 2)

**Issues:** [None / See task 3 blocker]
**Next Steps:** [What's next for this team]

---

## Design Team Checklist

**Lead:** [name] | **Status:** [status icon]

**Tasks:**
- [x] Task 1: [Brief description] ✅ Complete
- [ ] Task 2: [Brief description] ⏳ In progress (Assignee: visual-designer)
- [ ] Task 3: [Brief description] ❌ Blocked (Reason: ...)
- [ ] Task 4: [Brief description] ⏸️ Pending (Depends on Task 2)

**Issues:** [None / See task 3 blocker]
**Next Steps:** [What's next for this team]

---

## Quality Assessment

- **Math Team outputs:** [✅ Verified / ⚠️ Concerns noted]
  - Key points checked: [List from team lead highlights, or "None flagged"]
  - Random samples: [Which outputs sampled, or "None this update"]
- **Coding Team outputs:** [✅ Verified / ⚠️ Concerns noted]
  - Key points checked: [List from team lead highlights, or "None flagged"]
  - Random samples: [Which outputs sampled, or "None this update"]
- **Design Team outputs:** [✅ Verified / ⚠️ Concerns noted / ⚪ Not activated]
  - Key points checked: [List from team lead highlights, or "None flagged"]
  - Random samples: [Which outputs sampled, or "None this update"]
- **Cross-team coherence:** [✅ Consistent / ⚠️ Issues to resolve]

---

## Cross-Team Dependencies

- Math Task 5 → Coding Task 2: ✅ Handoff complete
- Coding Task 3 → Math clarification: ⏳ Awaiting response

---

## Risk Register

| Risk | Category | Likelihood | Impact | Mitigation | Owner | Status |
|------|----------|-----------|--------|-----------|-------|--------|
| — | — | — | — | — | — | Open |

**Last Updated:** [YYYY-MM-DD]

---

## Audit Log

- Full trace (all operations): `audit/full_trace.md`
- Summary (major events, decisions, approvals): `audit/summary.md`

---

## User Questions Answered

- **Q:** [User's question] - [Asked: YYYY-MM-DD]
  **A:** [Your answer with reasoning] - [Answered: YYYY-MM-DD]
  **Updated:** [Any changes to plan based on answer]

---

## ⏸️ Awaiting User Input

| Question | Asked by | File | Date |
|---|---|---|---|
| — | — | — | — |

---

## Recent Updates (Last 3)

1. [YYYY-MM-DD HH:MM UTC] - [What changed]
2. [YYYY-MM-DD HH:MM UTC] - [What changed]
3. [YYYY-MM-DD HH:MM UTC] - [What changed]
```

---

## 2. Task Assignment to Team Lead

Write to `communications/pi_to_<team>_lead_YYYY-MM-DD_HHMMSS.md`:

```markdown
### Task [N]: [SHORT DESCRIPTION]
- **Urgency:** HIGH / MEDIUM / LOW
- **Phase:** [Survey / Formulate / Design / Implement / Validate / Write-up]
- **Objective:** [What the team should achieve]
- **Deliverables:** [Specific outputs expected]

**High-Level Risk Assessment (PI):**
*Static - set at task creation*
- **Likelihood:** [High / Medium / Low] (How likely will issues occur?)
- **Impact:** [High / Medium / Low] (How severe if issues occur?)
- **Overall Risk:** [Critical / High / Medium / Low]
  - Critical: High likelihood + High impact
  - High: (High likelihood + Medium impact) OR (Medium likelihood + High impact)
  - Medium: (Medium + Medium) OR (High + Low) OR (Low + High)
  - Low: Low likelihood + Low impact
- **Potential problems:**
  - [What could go wrong at high level?]
  - [What assumptions might break?]
  - [What dependencies might fail?]
- **Mitigation:**
  - [How to reduce risk?]
  - [Early warning signs?]
  - [Backup approaches?]

**Task-Specific Risk Assessment (Team Lead):**
*Dynamic - team lead fills in and can update during project*
- [To be filled by team lead - see team lead instructions]

- **Dependencies:** [What this depends on from other teams, if any]
- **Context:** [Relevant files, prior outputs, or decisions]
- **Action:** [Suggested breakdown for the team lead to assign to specialists, including reviewer checkpoints]
- **Assigned to:** [Team lead name]
- **Reviewer checkpoint:** [Yes / No]
- **Time-Stamp:** [YYYY-MM-DD HH:MM UTC]
```

---

## 3. Team Proposal to User

Write to `user_comms/team_proposal_YYYY-MM-DD_HHMMSS.md`:

```markdown
# Team Proposal: [Project Title]
**Date:** [YYYY-MM-DD]

## Understanding of the Brief
[1-2 paragraph summary of what you understood from `user_brief.md` and the user's answers to your questions]

## Recommended Teams and Specialists

### Math Team — [NEEDED / NOT NEEDED]
- **Justification:** [Why this team is or is not needed]
- **Specialists:** [List only the needed specialists with a one-line justification for each]

### Coding Team — [NEEDED / NOT NEEDED]
- **Justification:** [Why this team is or is not needed]
- **Specialists:** [List only the needed specialists with a one-line justification for each]

### Design Team — [NEEDED / NOT NEEDED]
- **Justification:** [Why this team is or is not needed]
- **Specialists:** [List only the needed specialists with a one-line justification for each]

## Action Needed
Please review the proposed team composition and confirm, or indicate changes.
```

---

## 4. Escalation to User

Write to `user_comms/escalation_YYYY-MM-DD_HHMMSS.md`:

```markdown
# Escalation: [Brief Title]
**Date:** [YYYY-MM-DD]
**Urgency:** HIGH / MEDIUM
**Trigger:** [Scope change / Blocker / Inter-team conflict]

## Situation
[What happened and why this needs user input]

## Options
1. [Option A] — [Pros and cons]
2. [Option B] — [Pros and cons]

## PI Recommendation
[Your recommended course of action and rationale]

## Action Needed
[What specific decision or input is needed from the user]
```

---

## 5. Final PI Report

Write to `user_comms/final_report_YYYY-MM-DD.md` at the end of the Write-up phase, after all deliverables are assembled and the final sweep is complete.

```markdown
# Final PI Report: [Project Title]
**Date:** [YYYY-MM-DD HH:MM UTC]
**Phase:** Write-up Complete

## Summary
[1-2 paragraph summary of what was achieved, what research questions were answered, and what the key findings are]

## Deliverables
- [File path] — [Brief description, e.g. "Main paper (PDF)"]
- [File path] — [Brief description, e.g. "Code repository"]
- [File path] — [Brief description, e.g. "Supplementary figures"]

## Team Contributions
- **Math Team:** [Key contributions — theorems proved, derivations completed]
- **Coding Team:** [Key contributions — models implemented, experiments run]
- **Design Team:** [Key contributions — figures produced / Not activated]

## Quality Verification Summary
- All outputs approved by team reviewers: [Yes / Partial — list exceptions]
- Citation check complete (0 CITATION-UNVERIFIED items): [Yes / No]
- Final sweep complete (0 tags, 0 placeholders, 0 unverified citations): [Yes / No]
- Assumption audit complete: [Yes / No]

## Open Items
[Any unresolved issues, known limitations, deferred work, or follow-up recommendations. Write "None" if fully resolved.]

## Confidence & Limitations
[Overall assessment of result quality and any caveats the user should be aware of]
```
