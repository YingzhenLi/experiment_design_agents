# Research Process Protocol
**Established:** 2026-03-01
**Authority:** PI decisions (confirmed in system reflection Q&A session)

---

## Protocol 0 — Protocol Activation

### Pre-Phase-0: Project mode and deliverable format

Before the Phase 0 review document is prepared, the research-lead asks the PI **two
questions in a single message** — before reading any brief or issuing any work package:

**Question 1 — Project mode:**
> "Is this project a POC, an internal report, or a full deliverable?"

| Mode | Description |
|---|---|
| **POC** | Proof-of-concept: demonstrate feasibility. Core protocols only. |
| **Internal report** | A report for internal use only, not submitted externally. Core protocols + partial extensions (2b if novel math). |
| **Full deliverable** | A polished external-facing output (paper, demo, blog post, report for publication). All triggering rules apply. |

**Question 2 — Deliverable format** (only if mode = Full deliverable):
> "What is the expected output format? (LaTeX/PDF / HTML interactive demo / Other)"

The answer determines what `outputs/report/` contains at the end of Phase 3 and
informs how Protocol 8's publication-ready math documents will be used in the final product.

Both answers are recorded in the Phase 0 review document header.

### Rule
At Phase 0, before any work package is issued, the research-lead recommends which
protocols to activate for the project. The PI confirms or adjusts before work begins.

### Core protocols (always active — no PI decision needed)
| Protocol | Why always active |
|---|---|
| 1 — Assumption registry | Every project has load-bearing assumptions |
| 1b — Source material audit | Every project has PI-provided materials |
| 4 — Surfacing unclear gaps | Every project has ambiguities |
| 6 — Non-obvious implementation | Every project produces code or documents |
| 10 — Discarded results registry | Every project removes results at some point |

### Triggering rules for extensions
The research-lead applies these rules mechanically to the project brief:

| Trigger condition | Protocols activated |
|---|---|
| Full deliverable target (paper, interactive demo, or external-facing report) | 2 (red-team), 2b ([VERIFY] resolution), 5 (theory-experiment gap), 8 (dual math outputs), 11 (glossary) |
| Multi-team project | 3b (handoff acknowledgement), 7 (definitions.md), 11 (glossary) |
| Novel math derivations expected | 2b ([VERIFY] resolution), 7 (definitions.md), 8 (dual math outputs) |
| Code team + experiments present | 9 (implementability flag), 12 (testing plan) |
| Multi-phase project | 3 (mid-phase checkpoints, activated per work package not project-wide), 2c (task decomposition) |

Note: if multiple triggers apply, take the union of activated protocols.

**Mode → trigger mapping:**

| Mode | Trigger rules that apply |
|---|---|
| POC | None (core only) |
| Internal report | Multi-team, Novel math, Code+experiments, Multi-phase (if applicable); NOT full deliverable trigger |
| Full deliverable | All applicable triggers |

### Recommendation template
Filed as Section 3 of the batched Phase 0 review document:

```
## Protocol Activation Recommendation
Project: [name]
Date: [date]
Prepared by: research-lead

### Project Assessment
Mode:              [POC / internal report / full deliverable]
Deliverable format:[LaTeX/PDF / HTML interactive demo / other / N/A]
Teams:             [single / multi — list teams]
Phases:            [single / multi — list phases]
Novel math:        [yes / no]
Complexity signal: [one sentence from brief]

### Recommended Protocols

Core (always active):
  1, 1b, 4, 6, 10

Activated extensions:
  [Protocol #]  [Name]  — triggered by: [condition from triggering rules]
  ...

Not activated:
  [Protocol #]  [Name]  — [one-line reason]

### PI Decision
[ ] Confirmed as proposed
[ ] Adjusted: ___
```

### Batching with Protocols 1 and 1b
Protocols 0, 1, and 1b are always presented to the PI as a single Phase 0 review
document filed at `communications/phase0_review_<date>.md`. One PI interaction
covers all three before any work package is issued.

The document has three sections in order:
1. Source material audit findings and decisions needed (Protocol 1b)
2. Assumption registry with PI sign-off column (Protocol 1)
3. Protocol activation recommendation (Protocol 0)

### PI response window
The PI has **3 hours** to respond to the Phase 0 review document. If no response is
received, the research-lead proceeds with the proposed defaults and logs them in the
document.

---

## Protocol 1 — Assumption Registry

### Who populates it
The **research-lead** extracts all load-bearing assumptions from the PI's brief, with help
from team leads when the assumptions are domain-specific (e.g., math-lead flags statistical
assumptions; code-lead flags computational feasibility assumptions).

### Format
A table filed at `communications/assumption_registry_<date>.md`:

```
| Assumption | Source in brief | Impact if wrong | Status |
|---|---|---|---|
| V_TU analytically available | math_idea.md (implicit) | All estimators | AWAITING PI REVIEW |
| y_m* | θ_k conditionally iid | V_AU unbiasedness | AWAITING PI REVIEW |
| K ≤ 30 sufficient for theory | Phase 0 budget | E4 validation | AWAITING PI REVIEW |
```

### Gate
**Before any work package is issued**, the assumption registry is presented to the PI
as part of the batched Phase 0 review document (alongside Protocol 0 and 1b). Work
begins only after PI sign-off. If the PI corrects or rejects an assumption, the affected
work packages are revised before issuance.

### If an assumption is implicit / unclear
Research-lead surfaces it as an explicit question to the PI rather than embedding it silently.
If the assumption cannot be resolved from context, PI input is required before proceeding.

---

## Protocol 1b — Source Material Audit

### Rule
Before any PI-provided brief or reference material is distributed to teams, the
research-lead audits it for notation errors, ambiguities, and internal inconsistencies.

### What is checked
- Notation consistency: are index variables used consistently? (e.g. w_k vs w_m)
- Symbol collisions: does any symbol carry two different meanings?
- Internal consistency: do equations in the brief agree with each other?
- Undefined terms: are any key terms used without definition?

### Outcome
Audit findings are included in Section 1 of the batched Phase 0 review document
(Protocol 0). Each issue is stated with a specific question and a proposed default:

```
Issue: Section 2 uses w_k but Section 3 uses w_m for the same quantity.
Question: Which is correct?
Proposed default: w_m (weight over autoregressive steps, consistent with interface spec).
```

The PI either confirms the proposed default or provides a correction. Teams do not
receive the source material until the Phase 0 review is signed off.

### Scope
This audit covers PI-provided source documents only (briefs, reference notes, math
sketches). It does not cover papers or textbooks cited by the PI — those are the
teams' responsibility to read and interpret correctly.

---

## Protocol 2 — Red-Team Review

### When it happens
- At every **phase transition** (before handing off to the next phase)
- Before every **PI submission** (paper draft, results report, etc.)

### Scope
The red-team agent is given explicit license to:
- Challenge the team's implementation of the research direction
- Challenge the PI's own framing of the problem if the framing appears to introduce
  contradictions, unrealistic assumptions, or scope gaps

### Resolution process when red-team challenges PI framing

**Round 1:** Research-lead and math-lead attempt resolution internally:
- Is the challenge technically valid?
- Can the PI's framing be preserved with a minor clarification?
- Document the challenge and resolution attempt.

**Round 2:** If Round 1 does not resolve, research-lead writes a synthesis:
- Red-team's challenge (precise statement)
- Team's best counter-argument
- What specific clarification from the PI would resolve it

**Escalation:** If Round 2 does not resolve, escalate to the PI with:
- The red-team's challenge (verbatim from documentation)
- What was attempted in Rounds 1 and 2
- The specific yes/no or choice question that requires PI input

### Documentation requirement
All red-team challenges, especially those directed at PI framing, must be documented in
`audit/red_team_log.md` with:
- Date and phase
- Challenge statement
- Resolution (or escalation status)

---

## Protocol 3 — Mid-Phase Checkpoints

### Rule
Every PI team proposal and work package document must explicitly flag mid-phase checkpoints.

### Format in work packages
```
## Mid-Phase Checkpoint: [checkpoint name]
**Trigger:** After [specific deliverable] is complete
**What the PI reviews:** [one sentence — what question or output requires PI input]
**Work that gates on this checkpoint:** [list of subsequent tasks that cannot start until cleared]
```

### Purpose
Checkpoints within phases (not only at phase boundaries) allow the PI to course-correct
before a wrong direction propagates across an entire phase. The oracle V_TU assumption
would have been caught at a mid-Phase-1 checkpoint ("We are about to derive all estimators
assuming V_TU is analytically available — confirm this is correct before we proceed").

### PI response window
The PI has 24 hours to respond to a checkpoint. If no response is received, the
research-lead logs the default interpretation and proceeds, noting that the PI did not
respond within the window. Gated tasks remain blocked until the PI responds or the
research-lead escalates.

---

## Protocol 4 — Surfacing Unclear Gaps

### Rule
The research system should make its best effort to resolve unclear gaps using available
context before asking the PI. If a gap is unresolvable without PI input, ask directly —
do not embed an assumption silently.

### Threshold for escalation
Ask the PI when:
- The gap would change the direction of a phase (not just a detail within a task)
- Two reasonable interpretations of the brief lead to materially different work
- The research-lead and math-lead disagree on the right interpretation

Do not ask the PI for:
- Gaps resolvable by reading cited references or existing files
- Notation/formatting choices
- Minor implementation details within a clearly-scoped task

---

## Protocol 2b — [VERIFY] Tag Resolution

### Rule
Math team members must attempt to resolve all [VERIFY] and [ASSUMPTION] tagged items
before handing off to the PI. Escalation to the PI is only permitted when the team
genuinely cannot resolve the item (e.g., requires external data, involves a design
decision outside the team's authority, or requires compute not available to the team).

### At handoff
The H5 (math-to-PI) handoff document must include a section listing all [VERIFY] items
with one of three dispositions:
- **RESOLVED:** item is resolved; brief explanation of resolution
- **SCOPED:** item is acknowledged as out of scope for this submission; paper states the
  limitation explicitly
- **ESCALATE:** team cannot resolve; specific question for the PI stated

The PI does not need to review RESOLVED or SCOPED items unless they choose to.

---

## Protocol 2c — Team-Lead Task Decomposition

### Rule
Each team lead is responsible for decomposing tasks within their domain into
hypothesis-driven subtasks before assigning to specialists. A task is too broad if it
could reasonably lead to multiple dead-end exploration paths before the correct approach
is found.

### Responsibility boundary
- **Math tasks:** Math-lead decomposes (e.g., "prove or disprove that c_k = S²_{M,k} − V_AU
  can be centred without oracle V_AU" rather than "derive the CV estimator")
- **Code tasks:** Code-lead decomposes
- **Cross-team tasks:** Research-lead decomposes and assigns to the relevant team lead

### Escalation
If a team lead cannot decompose a task because the correct approach is genuinely unknown
(i.e., the task is exploratory research), they flag this to the research-lead before
starting, so the PI can set expectations appropriately.

---

## Protocol 3b — Handoff Acknowledgement

### Rule
Every receiving team must send a one-paragraph acknowledgement before beginning work
on a handoff. Silence does not mean acceptance.

### Format (filed in `communications/handoff_ack_<from>_to_<to>_<date>.md`)
```
## Handoff Acknowledgement: H2a — Math to Code

Received: `communications/handoff_h2a_math_to_code.md`
Date: 2026-03-01

Confirmed tasks: C-R1, C-R2, C-R3, C-R4, C-R5.

Feasibility flags:
- E4: K-cap of 30 prevents validating theoretical K*=100. Will flag in gap statement
  before Phase 3.
- Jackknife independent-sample design: noted in scope notes; will document in DESIGN comment.

No PI escalation needed. Proceeding.
```

If the acknowledgement contains a feasibility flag that requires PI input before work
can start, it is treated as a mid-phase checkpoint per Protocol 3.

If Experimental Scope Notes (Protocol 5) are present in the handoff, the acknowledgement
must include the line: "I have read the Experimental Scope Notes and my gap statement
will reference them." Absence of this line means the scope notes were not read — the
research-lead must follow up before the code team proceeds.

### Response window
The receiving team has 24 hours to file the acknowledgement. If not received, the
research-lead follows up directly before the team begins work.

---

## Protocol 5 — Theory-Experiment Gap Documentation

### Purpose
In ML research, theory makes idealized assumptions that experiments cannot always satisfy
exactly. The goal is not to force alignment but to ensure paper claims are honestly scoped
to what experiments actually test.

### Part A — Math-lead: Experimental Scope Notes (filed in H2 handoff)

For every theoretical result, math-lead includes a row in the Experimental Scope Notes
table in the H2 handoff document:

```
| Result | Exact validation requires | Realistic experiment can claim |
|---|---|---|
| M*_ANOVA = 3 | K ≥ 100 at N=300 | "Budget curve minimum is directionally
|              |                   |  consistent with M*=3; exact validation
|              |                   |  requires K > 30 cap" |
| Jackknife = 1.000 | Same samples | "Empirical ratio ≈ 1.0 is consistent with
|                   |              |  algebraic identity; independent-sample
|                   |              |  design introduces ±14% noise" |
```

### Part B — Research-lead work package: mandatory read prerequisite

The research-lead's work package to the code team must include an explicit prerequisite:

```
## Prerequisites (read before writing any experiment script)

1. Read `communications/handoff_h2_math_to_code.md` — full document.
2. Pay particular attention to Section: Experimental Scope Notes.
   For each experiment you design, your gap statement must reference
   the corresponding row in that table and stay within the stated
   "Realistic experiment can claim" boundary.
```

### Part C — Code-lead: Gap Statement (filed after experiments, before Phase 3)

After experiments run, the code-lead files `communications/experiment_gap_statement_<date>.md`
with one entry per experiment:

```
## E4 — Budget Allocation

Theory assumes: K unconstrained, N = K×M exactly.
Experiment uses: K ≤ 30, N varies with M due to cap.
Gap: E4 tests constrained optimum, not theoretical unconstrained M*=3.
Paper should claim: "Budget curve is consistent with the direction
  predicted by M*_ANOVA; exact validation requires relaxing K-cap."
Paper should NOT claim: "E4 validates M*=3."

Statistical power:
  R used: 50. Implied noise on variance ratio: ±14% (1/√50).
  Formal test: F-test on MLMC vs ANOVA variance ratio (R=50 ≥ 30 threshold).
  Conclusion strength: directional for MLMC reduction; exact ratio requires wider CI.
```

### Statistical power requirement

Confidence intervals are required on all variance ratio results, regardless of R.

Formal significance tests (F-test or permutation test) are additionally required when:
- R ≥ 30, AND
- the result is near a decision boundary (e.g., ratio close to 1.0 where the question
  is whether there is real reduction, or ratio close to a theoretical value)

When R < 30 due to compute constraints, the gap statement must explicitly document:
- Why R is compute-limited
- What the implied noise level is at the achieved R
- Which conclusions the available R supports and which it does not

The statistical power block is a mandatory field in every gap statement entry.

### Part D — Research-lead checkpoint review

The research-lead reviews the gap statement before Phase 3 begins (mid-phase checkpoint per
Protocol 3). The only review question: are the "Paper should claim" statements honest and
appropriately scoped? If any claim overreaches the experimental evidence, flag to PI before
the paper is written.

---

## Protocol 6 — Non-Obvious Implementation Choices

### Rule
Any implementation choice a reviewer would reasonably question must be documented at the
point of the choice — not in a separate design document.

### Three categories that trigger documentation

**Category A — Magic numbers and hard-coded values:**
```python
# DESIGN: beta_star=0 because CV-of-ANOVA is degenerate for any beta
# (Prop V7: (1/K)Σc_k = 0 identically). Setting beta=0 makes the
# collapse explicit rather than hiding it behind an optimised weight.
beta_star = 0.0
```

**Category B — Non-default experimental design choices:**
```python
# DESIGN: seed offset +2000 (not +1000 used by ANOVA/LOO/CV reps) ensures
# statistical independence between jackknife and ANOVA variance estimates.
# Consequence: ratio fluctuates around 1.0 rather than equalling 1.000 exactly
# (Prop V6 holds on same samples; independent samples introduce noise).
seed = 42 + r + 2000
```

**Category C — Fallback behaviour:**
```python
def loo_mc_estimator(samples, V_TU=None, w=None):
    """
    ...
    Design notes:
        When V_TU is None, returns anova_estimator(samples) directly (Theorem V3:
        LOO-MC with ANOVA-estimated V_TU is algebraically identical to ANOVA).
        V_TU=None is not a degraded fallback — it is the correct implicit-model
        behaviour. Providing V_TU explicitly is the oracle-only special case.
    """
```

### Enforcement
The code-lead's software engineer report (filed at task completion) includes a checklist
item: "All non-obvious choices in new or modified code have a `DESIGN:` comment or
`Design notes:` docstring section."

---

## Protocol 7 — Canonical Math Reference File

### Rule
Math-lead maintains `math_agents/comms/definitions.md` as the single source of truth
for all finalised theorem statements, proposition statements, and notation definitions.

### Status
- **Convenience summary:** Other math files may restate theorems locally for
  self-containment. This is acceptable and expected for agent context windows.
- **Tiebreaker:** If any file's statement of a theorem conflicts with `definitions.md`,
  `definitions.md` is authoritative. The conflicting file must be updated to match.

### Contents
```
## Notation
[All canonical symbol definitions]

## Finalised Results
| ID | Statement (one sentence) | Proved in | Confidence |
|---|---|---|---|
| Prop V1 | ANOVA estimator is unbiased for V_EU, V_AU, V_TU | step_vtU_estimation.md | HIGH |
| Theorem V3 | LOO-MC = simple MC = CV = ANOVA when V_TU estimated internally | step_vtU_estimation.md | HIGH |
...

## Open Items
| ID | Item | Status | Filed in |
|---|---|---|---|
| V2-gen | Cov(B-MS, W-MS) in non-Gaussian case | SCOPED | step_vtU_estimation.md |
```

### Update cadence
Math-lead updates `definitions.md` as part of completing every math task — not only
at the H5 handoff. The math task completion checklist includes:
"definitions.md updated with any new or revised theorem statements."

It must be current at every H5 handoff. A stale definitions.md is treated as an
incomplete task delivery.

---

## Protocol 8 — Dual Math File Outputs

### Rule
For every derivation task, math agents produce two separate files:

**File 1 — Derivation journal** (`math_agents/comms/step<N>_<name>.md`)
The honest record of the discovery process: includes failed approaches, self-corrections,
multiple attempts, and exploratory reasoning. This is the scientific record. It is never
cleaned up or edited after the fact.

**File 2 — Publication-ready math document** (`math_agents/comms/step<N>_<name>_appendix.md`)
A clean, linear presentation of only the final correct approach. No failed attempts,
no exploratory traces. Written as if presenting to a reader encountering the result
for the first time. This is the source for the deliverable's supporting math content
(paper appendix for LaTeX/PDF output; separate math section or linked PDF supplement
for HTML output; format determined by the deliverable format declared at Phase 0).

### Mathematical equivalence requirement
The appendix file must present exactly the same mathematical content as the final
correct section of the derivation journal — same theorem statements, same proof steps,
same assumptions. The math-lead is responsible for verifying equivalence before H5
handoff. Any divergence between the two is a bug, not a feature.

### Who writes which, and when

**Phase 1 (math development):** The same math agent writes both files in the same session.
The journal is produced first (natural discovery order). The appendix document is written
at the end of the session as a clean consolidation of the final correct approach — while
the derivation is fresh. Math-lead performs the first equivalence check at Phase 1 completion.

**Phase 3 (deliverable production):** The deliverable writer checks each appendix document
against the current deliverable structure:
- If the result is stable and unchanged: use the Phase 1 appendix document directly.
- If the result was restructured: update the appendix document and log the change.
- If the result was removed: register in `discarded/registry.md` (Protocol 10).

Math-lead performs a second equivalence check on any appendix document that was updated
in Phase 3, before the deliverable is submitted.

### Equivalence check procedure
Math-lead reads both files side by side and confirms:
- Same theorem statement (identical assumptions, identical conclusion)
- Same proof steps (no steps omitted or added without justification)
- Same notation (consistent with glossary and definitions.md)

Any divergence is a bug. The appendix document is corrected to match the journal's
final correct section. The journal is never edited.

---

## Protocol 9 — Code-Lead Implementability Flag

### Rule
As part of the handoff acknowledgement (Protocol 3b), the code-lead reads the math
handoff and flags any experiment or estimator that **cannot** be implemented with the
available tools and compute budget.

### Scope
The code-lead is not required to verify mathematical correctness — that is the math
team's responsibility. The check is strictly practical:
- Is the required computation feasible within the available compute budget?
- Is there a numerical implementation of this formula (no closed form needed beyond
  what PyTorch/numpy can compute)?
- Does the required parameter range (e.g., K=100) fit within system constraints?

### Outcome
- Implementable experiments: proceed without PI involvement.
- Flagged experiments: added to the handoff acknowledgement as a feasibility flag,
  treated as a mid-phase checkpoint (Protocol 3), and resolved with PI before
  the experiment script is written.

---

## Protocol 10 — Discarded Results Registry

### Rule
When any result, derivation, experiment, or deliverable section is removed from the
active work, it must be registered before removal.

### Directory structure
```
discarded/
  registry.md          ← index of all discarded items
  step2_simple_mc/     ← one subdirectory per discarded item
  e2b_vtU_comparison/
  ...
```

### Registry entry format (`discarded/registry.md`)
```
| Item | Type | Removed from | Reason | Timestamp | Original location |
|---|---|---|---|---|---|
| Oracle simple MC | Math derivation + paper section | paper.tex Sec 3.1, App step2 | PI direction: oracle V_TU not realistic | 2026-02-28 | math_agents/comms/step2_simple_mc.md |
| E2b oracle comparison | Experiment | paper.tex Sec 5.2 | Oracle V_TU reframe | 2026-02-28 | outputs/experiments/e2b_vtU_comparison.json |
```

### What is NOT moved
Original files stay in their existing locations — only a registry entry is added.
The discarded/ directory contains the registry and any supplementary notes, not
copies of the original files (which remain findable via their original paths).

---

## Protocol 11 — Glossary of Naming Conventions

### Location and ownership
`communications/glossary.md` — cross-team shared language contract.

Math-lead owns and maintains it, since most new concepts originate from mathematical
derivations. Code-lead contributes entries when an implementation concept needs a name
that has no direct mathematical counterpart.

### Distinct from definitions.md
| File | Location | Audience | Purpose |
|---|---|---|---|
| `definitions.md` | `math_agents/comms/` | Math team | Theorem statements, confidence levels, [VERIFY] status |
| `glossary.md` | `communications/` | All teams + deliverable readers | Term definitions, operation levels, naming collision warnings |

### Three moments of use

**Moment 1 — Phase 0: known terms defined upfront**
Math-lead populates the glossary with all terms appearing in the PI's brief before any
work package is issued. Format:

```
| Term | Definition | Level of operation | Do not confuse with |
|---|---|---|---|
| LOO-MC | Leave-one-step-out MC: omits one of M steps within a draw | Within-draw (over M) | Jackknife |
| Jackknife | Leave-one-draw-out: omits one of K outer draws | Across draws (over K) | LOO-MC |
| Oracle regime | V_TU supplied externally (e.g. GP closed form) | — | Implicit-model regime |
```

The "Do not confuse with" column is mandatory when a term shares vocabulary with another
term or with standard usage in the field. This is the primary mechanism for catching
naming collisions before they propagate.

**Moment 2 — During research: new terms registered before first use**
A term cannot appear in any derivation file, code file, or deliverable section until it
has a glossary entry. Math-lead adds entries as new concepts emerge. Code-lead adds
entries for implementation-specific terms. Either may flag a naming conflict to the
research-lead if a proposed term collides with an existing entry.

**Moment 3 — Red-team review: naming consistency check**
One explicit item in every red-team review checklist:
- Does any term in the deliverable conflict with standard usage in the field?
- Does any term conflict with another term already in the glossary?
- Are the "Do not confuse with" warnings reflected in the deliverable (e.g. as footnotes
  or definitions at first use)?

If yes to any: rename or add a clarifying footnote before submission.

### Code-math naming bridge
Code variable and function names must mirror glossary terms wherever possible:

```python
loo_mc_estimator()           # matches glossary: LOO-MC = leave-one-step-out
jackknife_anova_estimator()  # matches glossary: Jackknife = leave-one-draw-out
```

If a code name diverges from the glossary term, a `# DESIGN:` comment (Protocol 6)
must explain why.

---

## Protocol 12 — Mandatory Testing Plan

### Two-stage authorship

**Stage 1 — Research-lead: testing requirements stub**
Filed at `communications/testing_requirements_<date>.md` alongside the code work package,
before the code team begins work. Specifies what mathematical guarantees and performance
requirements must be verified in code:

```
## Testing Requirements — [Project / Phase]
Date: <date>
Author: research-lead

### Hard guarantees (must pass to machine precision)
Results derived algebraically — tests must pass with zero tolerance:
- anova_estimator(s).V_EU == loo_mc_estimator(s, V_TU=None).V_EU
  [Theorem V3, same samples]
- (1/K)Σ c_k == 0 for CV control variate on any input
  [Prop V7: algebraic identity, model-free]

### Empirical sanity checks (directional, over R=10 reps)
Results that are statistical — tests check direction and rough magnitude:
- MLMC variance ratio vs ANOVA < 1.0 [Prop MLMC: reduction expected]
- E[V̂_EU^ANOVA] within 20% of V_EU_exact [Prop V1: unbiasedness]

### Performance requirements
- jackknife_anova_estimator: completes within 5× wall-clock of anova_estimator at K=30
```

**Stage 2 — Code-lead: full testing plan**
Filed at `communications/testing_plan_<date>.md` before any experiment script is run.
References the testing requirements stub and expands it with implementation-level detail:

```
## Testing Plan — [Project / Phase]
Date: <date>
Author: code-lead
References: communications/testing_requirements_<date>.md

### Unit tests
[One entry per function/module — input validation, dtype handling,
 shape correctness, edge cases (K=3, M=2, T=1)]

### Integration tests
[Cross-estimator consistency checks from hard guarantees above]

### Statistical sanity checks
[How empirical checks are run: R, seed, tolerance, pass criterion]

### Performance tests
[How performance requirements are measured: K values, timing method]

### What relies on static review only (and why)
[Explicit list of what is NOT tested — prevents silent omission]
```

### Three testability tiers

| Tier | Source | Pass criterion | Example |
|---|---|---|---|
| Hard guarantee | Algebraic theorem | Machine precision, zero tolerance | LOO = ANOVA on same samples |
| Empirical sanity | Statistical proposition | Directional over R=10 reps | MLMC ratio < 1.0 |
| Performance | Interface / budget spec | Wall-clock within stated bound | Jackknife < 5× ANOVA at K=30 |

### Tolerance specification
For each hard guarantee in the testing plan, the code-lead must specify the actual
test tolerance used and justify it:

```
Hard guarantee: anova_estimator(s).V_EU == loo_mc_estimator(s, V_TU=None).V_EU
Tolerance used: atol=1e-12 (float64 summation order may prevent exact zero)
Justification: Between-MS and within-MS computed via separate torch.sum calls;
               floating-point rounding prevents machine-zero difference but 1e-12
               is well within numerical noise floor for this computation.
```

If machine precision cannot be achieved for a stated hard guarantee, the code-lead
documents why and proposes an alternative tolerance. The research-lead reviews the
justification — a tolerance that is too loose (e.g. atol=0.01 for an algebraic identity)
must be flagged back to the math-lead to confirm the result still holds under that tolerance.

### Gate
The full testing plan must be filed before any experiment script is written. It is
reviewed by the research-lead as part of the handoff acknowledgement process (Protocol 3b).
Any item in the testing requirements stub that is missing from the testing plan must be
explicitly listed under "static review only" with a justification.

---

## Summary of Established Protocols

| Protocol | Description |
|---|---|
| PI communication | `system/protocols/pi_communication_protocol.md` |
| 0+1+1b — Phase 0 review (batched) | Pre-Phase-0: research-lead asks mode (POC/internal/full) + deliverable format (if full). Then single document `communications/phase0_review_<date>.md`: source audit findings + assumption registry + protocol activation. PI confirms all within 3 hours. |
| 2 — Red-team review | Phase transitions + PI submissions; may challenge PI framing; 2-round resolution |
| 2b — [VERIFY] resolution | Math team resolves before handoff; escalate only when cannot; H5 lists dispositions |
| 2c — Task decomposition | Team lead decomposes within their domain; escalate if approach genuinely unknown |
| 3 — Mid-phase checkpoints | Flagged in every work package; gated tasks cannot start until PI clears |
| 3b — Handoff acknowledgement | Receiving team files one-paragraph ack with feasibility flags before starting |
| 4 — Surfacing unclear gaps | Surface to PI when gap changes a phase's direction; not for details |
| 5 — Theory-experiment gap | Math-lead scope notes in H2 handoff; code-lead gap statement with CIs before Phase 3 |
| 6 — Non-obvious implementation | DESIGN: comments and Design notes: docstrings; enforced via engineer report checklist |
| 7 — Canonical math reference | definitions.md as convenience summary and tiebreaker; updated at every H5 handoff |
| 8 — Dual math file outputs | Derivation journal + publication-ready document per task; mathematically equivalent |
| 9 — Implementability flag | Code-lead flags infeasible experiments in handoff ack; others proceed without PI |
| 10 — Discarded results registry | discarded/registry.md with timestamp; original files stay in place |
| 11 — Glossary of naming conventions | communications/glossary.md; math-lead owned; terms registered before first use; red-team checks naming consistency |
| 12 — Mandatory testing plan | Research-lead files requirements stub (hard guarantees / sanity checks / performance); code-lead files full plan before any experiment script; both in communications/ |
