# Protocol: Math Verification

Read this file at the start of every task cycle before acting.

## Who Uses This Protocol

math-lead, math-team-reviewer.

## Mandatory Checklist for Verifying Results Against Source Material

Run this checklist whenever a mathematical result references external source material:

1. **Identify the exact result used.** State the theorem, lemma, or definition number and page from the reference.
2. **Locate the source.** Open the file or URL for the reference material.
3. **Check assumptions.** Confirm that the assumptions of the referenced result match the problem setup exactly. List any differences found.
4. **Check notation.** Confirm that notation is consistent between the reference and the derivation. Note any renamings.
5. **Check kernel/function type.** If the result depends on a specific kernel, distribution, or function class, confirm the exact type used in the reference matches what is implemented.

## On Mismatch Found

If any step above finds a discrepancy:

1. Raise an `ANOMALY` flag — append to `audit/full_trace.md`:
   ```
   [TIMESTAMP] [math-team-reviewer] [ANOMALY] Mismatch: [describe discrepancy in one line]
   ```
2. Write a summary entry to `audit/summary.md`
3. Do NOT approve the output
4. Notify math-lead: the math team has **one correction cycle** to resolve

## Correction Cycle

The math team (math-lead + relevant specialist) revises the derivation to match the source.
After revision, math-team-reviewer runs the full checklist again.

If the mismatch is resolved: log `RESOLVED` to audit, approve, proceed.

If unresolved after one cycle: escalate to PI (research-lead) using the user-dialogue protocol.
PI surfaces the issue to the user.
