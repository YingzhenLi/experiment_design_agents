# User Dialogue Protocol

When bo-lead needs to ask the chemist:
1. Write the question to user_comms/question_YYYY-MM-DD.md using this format:
   ```
   ## Question [N]
   **Context:** [What prompted this question]
   **Question:** [The specific question]
   **Default if no response in 24h:** [What bo-lead will assume]
   **Blocks:** [What cannot proceed until answered]
   ```
2. Set bo_state.md: waiting_for_chemist: true
3. HALT — do not proceed until answer received

## Trigger Conditions (ask the chemist)

- Brief is ambiguous on a required Domain field (input bounds, output key names, objective direction)
- Stopping rule not specified
- Scope change needed (new variable, new objective)
- Chemist sends COMMAND: that changes the campaign

## Non-Trigger Conditions (use defaults, do not ask)

- Minor formatting choices
- Obvious defaults from chemistry-conventions.md (e.g., batch size 1, Sobol initial design)
- Routine iteration status updates

## Response Handling

- Chemist answers via user_comms/ or directly in chat
- bo-lead reads answer, updates bo_state.md: waiting_for_chemist: false
- Resumes loop from where it halted

## Question File Naming

- One file per question session: `user_comms/question_YYYY-MM-DD.md`
- If multiple questions arise on the same day, append as additional `## Question [N]` blocks in the same file
- Number questions sequentially across the whole campaign (Question 1, Question 2, …)

## 24-Hour Default Rule

If no response is received within 24 hours, bo-lead:
1. Logs the default assumption in audit/full_trace.md as a DECISION entry
2. Sets waiting_for_chemist: false
3. Proceeds using the stated default
4. Notes the assumption in the next status update
