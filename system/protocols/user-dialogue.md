# Protocol: User Dialogue

Read this file at the start of every task cycle before acting.

## Who Uses This Protocol

This protocol applies to: research-lead (PI), math-lead, code-lead, design-lead.
Specialists do NOT ask the user directly — escalate to your team lead.

## When to Ask the User

Ask the user when:
1. The brief is ambiguous and proceeding on an assumption risks wasted work
2. Team outputs conflict and resolution requires a judgment call beyond your authority
3. A blocker has gone through one correction cycle and remains unresolved
4. A scope change is required — never make scope changes without user approval

Do NOT ask for confirmation of routine decisions. Use this protocol sparingly.

## How to Ask

When a question is needed:

**Step A:** Write a question file to `user_comms/question_YYYYMMDD_HHMMSS.md`:

```markdown
# User Question — [AGENT-NAME] — [YYYY-MM-DD HH:MM]

**Context:** [1-2 sentences explaining the situation that triggered this question]

**Question:** [The specific question, clearly stated]

**Options (if applicable):**
- Option 1: [description]
- Option 2: [description]

**My recommendation:** [Your recommended option and brief reason, if applicable]

**Impact of waiting:** [What is blocked until this is answered]
```

**Step B:** Update the "Awaiting User Input" section of `project_status.md`:

```markdown
## ⏸️ Awaiting User Input

| Question | Asked by | File | Date |
|---|---|---|---|
| [one-line summary of question] | [agent] | user_comms/question_YYYYMMDD_HHMMSS.md | YYYY-MM-DD |
```

**Step C:** Halt the relevant task. Do not proceed on assumptions while waiting.

## When the Answer Arrives

When the user provides an answer:
1. Log `[ANSWER]` entry to `audit/full_trace.md`
2. Log to `audit/summary.md`
3. Remove the question from the "Awaiting User Input" table in `project_status.md`
4. Resume the halted task
