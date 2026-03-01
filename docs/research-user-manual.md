# Research System — User Manual
**Audience:** Human user (PI)
**Last updated:** 2026-03-01
**Protocol reference:** `system/protocols/`

---

## 1. What This System Is

This is a multi-agent AI research system for producing ML research outputs. A team of
specialised AI agents handles mathematical derivations, code implementation, experiments,
and deliverable production. You, the PI, set the direction and make decisions at key points.

### The roles

| Role | Who | Responsibility |
|---|---|---|
| PI | You (human) | Direction, decisions, final authority |
| Research-lead | AI coordinator | Reads your brief, issues work packages, manages handoffs, surfaces decisions to you |
| Math-lead | AI | Coordinates mathematical derivations; owns definitions.md and glossary |
| Code-lead | AI | Coordinates implementation and experiments |
| Red-team | AI | Challenges assumptions and results at phase transitions |

### The typical project lifecycle

```
Phase 0 (Planning)  →  Phase 1 (Mathematics)  →  Phase 2 (Code + Experiments)  →  Phase 3 (Deliverable)
      ↑                                                                                        ↓
      └──────────────────────────── Post-project feedback loop ──────────────────────────────┘
```

### Your role in brief
You provide the research brief. You confirm a small number of decisions at key points.
Everything else is handled by the team. The system is designed so that your required
input is minimal but well-timed — decisions are surfaced to you before they become
costly to reverse.

---

## 2. How to Give Feedback — COMMAND vs Suggestion

Every message you send to the system is interpreted in one of two ways.

### Default: Suggestion

Any message without a special marker is treated as a **suggestion**. Before acting,
the research-lead writes a one-paragraph interpretation of what will change and what
will not change, and presents it to you for confirmation. You confirm or correct, then
the team executes.

This prevents the team from adding elements you did not ask for (a common failure mode
in earlier projects, e.g. "remove oracle V_TU" being interpreted as "keep it as a
comparison baseline").

**Example:**
> You: "I think the budget section should come before the variance section."
>
> Research-lead: "We understand this to mean: Section 3.7 (Budget) will move before
> Section 3.5 (Variance reduction). The ordering of all other sections is unchanged.
> Confirm?"
>
> You: "Yes." → Team executes.

### COMMAND

If you prefix your message with `COMMAND:`, the team repeats the command verbatim and
implements it exactly — no interpretation step, no additions, no retained comparisons.

**Example:**
> You: "COMMAND: remove oracle V_TU from the paper entirely."
>
> Research-lead: "COMMAND received: remove oracle V_TU from the paper entirely.
> Implementing now."

**Use COMMAND when** you want strict execution with no team judgment overlaid — removing
a section, resetting a direction, or overriding a team recommendation.

**Use the default (no marker) when** you want the team to interpret your intent and
confirm before acting, especially for structural changes.

---

## 3. Phase 0 — Planning and Confirmation

Phase 0 is the only phase where your input is required before any work begins.

### Pre-Phase-0: Two questions before anything else

Before reading your brief or preparing any documents, the research-lead will ask
you **two questions in a single message:**

**Q1 — Project mode:**
> "Is this project a POC, an internal report, or a full deliverable?"

| Mode | What it means | Protocols active |
|---|---|---|
| POC | Demonstrate feasibility; internal use only | Core only (1, 1b, 4, 6, 10) |
| Internal report | A report for team/internal use; not published externally | Core + partial extensions (2b if novel math; 9, 12 if code + experiments) |
| Full deliverable | A polished output for external audiences (paper, demo, blog post) | All triggering rules apply — see Protocol 0 |

**Q2 — Deliverable format** (only asked if mode = Full deliverable):
> "What is the expected output format? (LaTeX/PDF / HTML interactive demo / Other)"

This determines what `outputs/report/` will contain at the end and how the math
team's supporting documents are incorporated into the final product.

Once you answer, the research-lead prepares the Phase 0 review document.

### All three confirmations are batched into a single document

All three planning confirmations are batched into a **single document** presented
to you after the pre-Phase-0 questions.

### What you provide
Your research brief (e.g. `math_idea.md`) and any reference materials.

### What the research-lead produces
A single Phase 0 review document filed at `communications/phase0_review_<date>.md`
with three sections:

**Section 1 — Source material audit**
Any notation errors, ambiguities, or inconsistencies found in your brief. Each issue
is presented with a proposed default resolution. You confirm the default or provide
a correction.

Example entry:
```
Issue: Section 2 uses w_k but Section 3 uses w_m for the same quantity.
Proposed default: w_m (weight over autoregressive steps).
PI decision: [ ]
```

**Section 2 — Assumption registry**
All load-bearing assumptions extracted from your brief, including implicit ones. You
sign off on each. Any assumption you do not recognise should be questioned — it was
likely embedded without being explicitly stated.

Example entry:
```
| Assumption                  | Source        | Impact if wrong   | PI sign-off |
| V_TU analytically available | math_idea.md  | All estimators    | [ ]         |
```

**Section 3 — Protocol activation**
A recommendation for which of the system's protocols to activate for this project,
based on explicit triggering rules (see Section 8). You confirm or adjust.

Example entry:
```
Activated: 2 (red-team), 5 (theory-experiment gap), 8 (dual math outputs)
  — triggered by: full deliverable target
Not activated: 2c (task decomposition) — single math-lead, low coordination risk
```

### Your response window
**3 hours.** If you do not respond, the research-lead proceeds with all proposed
defaults and logs them. Work packages are issued after sign-off.

### What happens if you miss something at Phase 0
Surface it as a suggestion (Section 2) as soon as you notice. The earlier the better —
a missed assumption caught at Phase 0 costs nothing to correct; the same assumption
caught at Phase 3 requires rewriting the deliverable.

---

## 4. Phase 1 — Mathematics

### What the team does
The math team derives all theoretical results (propositions, theorems, proofs). They
produce two files per result: a derivation journal (honest discovery record) and a
clean publication-ready document. They maintain `definitions.md` (theorem reference) and
contribute to `communications/glossary.md` (shared terminology).

### What you may be asked during Phase 1

**Mid-phase checkpoints** (Protocol 3): If the work package flagged a checkpoint,
you will be asked to confirm a specific question before gated tasks proceed. Example:
> "We are about to derive all estimators assuming V_TU is analytically available.
> Confirm this is correct before we proceed."

**Unclear gaps** (Protocol 4): If the team encounters an ambiguity that would change
the direction of the phase, they surface it to you with a specific question.

**Red-team escalation** (Protocol 2): At the end of Phase 1, a red-team agent reviews
all results. If the red-team challenges your framing of the problem and two rounds of
internal resolution fail, the challenge is escalated to you with a clear statement of
the issue and a specific yes/no question.

### What you receive at the end of Phase 1
The H5 handoff document listing all mathematical results with their confidence levels
(HIGH / MEDIUM) and a disposition for all open items (RESOLVED / SCOPED / ESCALATE).

---

## 5. Phase 2 — Code and Experiments

### What the team does
The code team implements all estimators, runs experiments, and produces results.
Before writing any experiment script, they file a testing plan and read the math
team's Experimental Scope Notes (what theory requires vs what experiments can claim).

### What you may be asked during Phase 2

**Feasibility flags** (Protocol 9): If an experiment cannot be run with available
tools or compute budget (e.g. theory requires K=100 but system caps at K=30), this
is surfaced as a mid-phase checkpoint before the script is written.

**Mid-phase checkpoints** (Protocol 3): Same as Phase 1 — flagged in the work
package, presented when triggered.

### What you receive at the end of Phase 2
Experiment results (JSON + figures) and a gap statement (`communications/experiment_gap_statement_<date>.md`)
mapping each experiment to its theoretical counterpart, stating what the deliverable should
and should not claim, and reporting confidence intervals on all variance ratio results.

### What the gap statement looks like
```
## E4 — Budget Allocation
Theory requires: K ≥ 100. Experiment uses: K ≤ 30.
Paper should claim: "Budget curve is directionally consistent with M*=3."
Paper should NOT claim: "E4 validates M*=3."
Statistical power: R=50, ±14% noise. F-test reported.
```

Read the gap statement before Phase 3 begins. If any "should claim" statement
seems too strong or too weak, surface it as a suggestion before the deliverable is written.

---

## 6. Phase 3 — Deliverable Production

### What the team does
A math agent produces the deliverable using the publication-ready math documents from
Phase 1 and the experiment results from Phase 2. The format is determined by your
answer to the pre-Phase-0 format question. The gap statement governs what experimental
claims are made.

### What you may be asked during Phase 3

**Gap statement overreach**: If the research-lead finds that a draft claim exceeds
what the experiments support, it is flagged to you before it appears in the deliverable.

**Red-team review** (Protocol 2, full deliverable mode only): At the end of Phase 3,
before the deliverable is submitted to you, a red-team agent reviews it. Any unresolved
challenge is escalated to you.

**Supporting math document updates**: If any mathematical result changed during Phase 3,
the math-lead performs an equivalence check on the updated document and confirms it
matches the Phase 1 derivation journal.

### What you receive

| Deliverable format | What is produced |
|---|---|
| LaTeX/PDF | `outputs/report/paper.tex` + compiled `paper.pdf` |
| HTML interactive demo | `outputs/report/index.html` + assets directory; supporting math as linked PDF or rendered section |
| Other | Format agreed at Phase 0; output in `outputs/report/` |

The deliverable makes only claims that are supported by results in the gap statement.

---

## 7. Post-Project Feedback — Improving the System

After a project is complete, you can run a structured feedback session to improve
the research system for future projects. This is what produced the protocols in this
manual.

### How to trigger it
Tell the system:
> "Start the self-reflection process. Research-lead and team leads should self-reflect
> and provide me a report. Then ask me questions about the research process."

Or to focus specifically on the system:
> "Self-reflect on the entire process and how to improve the research system."

### What the system produces
Two reports filed in `user_comms/`:

**Team feedback report** (`team_feedback_report_<date>.md`): What went well and what
can be improved in the math, code, and experimental work.

**System reflection report** (`system_reflection_<date>.md`): What went well and
what can be improved in the research process, coordination, and communication protocols.

### How the feedback session works
The research-lead reads both reports and asks you targeted questions — one at a time
or in small batches — about specific system improvement proposals. Each question
presents options with tradeoffs. You answer; the research-lead implements confirmed
decisions as protocol updates.

**The same COMMAND vs suggestion rules apply here.** If you want to direct a specific
change without discussion, use `COMMAND:`. If you want to discuss options, answer
naturally and the research-lead will propose an interpretation.

### How your answers are recorded (Question Document Convention)

Question documents in `user_comms/` are named `<title>.md`. After you answer, they
are renamed `<title>_answered.md`. Two paths:

**Path A — Edit the document directly:**
Open the file, write your answers inline beneath each question, then tell the
research-lead: "I've finished editing [filename]." The research-lead renames the file.

**Path B — Answer in conversation:**
Reply to the questions in chat. The research-lead transcribes your answers into the
document and asks you to confirm before renaming. To skip the confirmation step for
a session, say "skip verification for this session" — this resets next session.

### What gets updated
Confirmed decisions are written into the protocol files in `system/protocols/` and
into the research-lead's persistent memory. They apply to all future projects
automatically — you do not need to repeat them.

### What makes a good feedback session
- Focus on the **process**, not the content of the specific project
- Be specific about failures: "the team kept comparing back to oracle V_TU after I
  told them to remove it" is more actionable than "the revision was messy"
- The research-lead will ask follow-up questions; answer them directly and the system
  will propose protocol language for you to confirm

---

## 8. Protocol Quick-Reference Index

Full protocol text is in `system/protocols/research_process_protocol.md`.
PI communication protocol is in `system/protocols/pi_communication_protocol.md`.

| # | Protocol | When it fires | Your involvement |
|---|---|---|---|
| PI comm. | Suggestion vs COMMAND | Every interaction | You confirm suggestions; COMMANDs execute directly |
| PI comm. | Question docs (_answered) | When research-lead asks you questions | Path A: edit + notify; Path B: chat + verify (opt-out session-only) |
| Pre-0 | Mode + format questions | Before Phase 0 | You answer mode + deliverable format (if full deliverable) |
| 0+1+1b | Phase 0 review (batched) | Start of every project | You confirm within 3 hours |
| 2 | Red-team review | Phase transitions + PI submissions | Only if escalation reaches you |
| 2b | [VERIFY] resolution | Math handoff | Only if team cannot resolve (ESCALATE item) |
| 2c | Task decomposition | During phases | Only if approach genuinely unknown |
| 3 | Mid-phase checkpoints | As flagged in work packages | You confirm within 24 hours |
| 3b | Handoff acknowledgement | Between teams | No involvement unless feasibility flag raised |
| 4 | Surfacing unclear gaps | During any phase | You answer when gap changes phase direction |
| 5 | Theory-experiment gap | Before Phase 3 | Read gap statement; flag overreaching claims |
| 6 | Non-obvious implementation | During coding | No involvement |
| 7 | definitions.md | During math work | No involvement |
| 8 | Dual math outputs | During math work | No involvement |
| 9 | Implementability flag | Code handoff | Only if flag raised (becomes checkpoint) |
| 10 | Discarded results registry | When results removed | No involvement |
| 11 | Glossary | During all phases | No involvement |
| 12 | Testing plan | Before experiments | No involvement unless tolerance dispute |

**Your involvement summary:** You answer mode + format before Phase 0 begins. You are
directly involved in 0+1+1b (always), 3 (when triggered), 4 (when triggered), and 5
(before Phase 3). Everything else runs without requiring your input unless something
unexpected occurs.

---

## 9. File Structure Reference

```
workspace/current/
│
├── user_brief.md                    ← Your research brief (read-only for teams)
├── math_idea.md                     ← Mathematical foundations (read-only for teams)
│
├── communications/                  ← All cross-team documents
│   ├── phase0_review_<date>.md      ← Phase 0 batched confirmation (you sign here)
│   ├── assumption_registry_<date>.md
│   ├── glossary.md                  ← Shared terminology
│   ├── interface_spec.md            ← Math↔Code technical contract
│   ├── handoff_*.md                 ← Phase transition documents
│   ├── handoff_ack_*.md             ← Team acknowledgements
│   ├── testing_requirements_<date>.md
│   ├── testing_plan_<date>.md
│   └── experiment_gap_statement_<date>.md  ← Read before Phase 3
│
├── math_agents/comms/               ← Math team internal documents
│   ├── definitions.md               ← Canonical theorem reference
│   └── step<N>_<name>.md + step<N>_<name>_appendix.md
│
├── coding_agents/comms/             ← Code team reports
│
├── outputs/
│   ├── code/                        ← All estimator and experiment code
│   ├── experiments/                 ← JSON results + figures
│   └── report/                      ← Deliverable files (format set at Phase 0)
│
├── audit/
│   ├── full_trace.md                ← Complete decision record
│   ├── summary.md                   ← High-level audit log
│   └── red_team_log.md              ← Red-team challenge record
│
├── discarded/
│   └── registry.md                  ← Index of removed results with timestamps
│
└── user_comms/                      ← Documents prepared for you
    ├── team_feedback_report_<date>.md
    ├── system_reflection_<date>.md
    └── <question_doc>_answered.md   ← After you answer; original was <question_doc>.md
```

System-level files (protocols and this manual) live in `system/` at the project root,
not inside any workspace, so they apply to all future projects.

---

*For protocol details, see `system/protocols/`. For project-specific decisions, see
`communications/phase0_review_<date>.md` and `audit/summary.md`.*
