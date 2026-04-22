# Chemistry Bayesian Optimisation — Conventions Reference

This file is the single authoritative reference for all agents in the minimum BO agent system.
Read it before implementing anything. When in doubt, follow what is written here.

---

## 1. Output vs Objective Distinction — IMPORTANT

**Output**: a measured experimental response. Examples: yield, selectivity, conversion, impurity,
productivity, cost. Outputs are facts about the world.

**Objective**: a goal attached to an output. Examples: maximise yield, minimise impurity,
hit a target selectivity. Objectives encode the chemist's intent.

These are NEVER the same object. Conflating them causes silent modelling errors.

**Correct pattern — always define Outputs first, then attach Objectives:**

```python
from bofire.data_models.features.api import ContinuousOutput
from bofire.data_models.objectives.api import MaximizeObjective

yield_output = ContinuousOutput(
    key="yield",
    objective=MaximizeObjective(w=1.0, bounds=[0, 100]),
)
```

`yield` is the ContinuousOutput. `MaximizeObjective(w=1.0, bounds=[0, 100])` is attached to it.
They are distinct concepts even when written together.

---

## 2. Variable Types

| Class | Chemistry examples | Required parameters |
|---|---|---|
| `ContinuousInput` | temperature, time, equivalents, concentration, flow rate | `bounds=[min, max]` |
| `CategoricalInput` | catalyst, solvent, ligand, base | `categories=[...]` |
| `ContinuousOutput` | yield, selectivity, conversion | attach Objective separately |

Use BoFire feature classes whenever available. Do not invent plain Python variables to
represent domain inputs or outputs — the Domain object must know about them.

---

## 3. Constraint Formats

- **Bounds on continuous inputs**: encode directly on `ContinuousInput(bounds=[min, max])`.
- **Mixture constraints** (e.g. solvent fractions sum to 1): use BoFire `LinearConstraint`.
- **Incompatible combinations** (e.g. catalyst A cannot be used with ligand X): document as
  `NoCrossConstraint` or the nearest equivalent BoFire constraint type.
- **Hardware or safety limits**: encode as bounds on the relevant input; never leave them implicit.

**NEVER expect the surrogate model to learn constraints from data. Encode them explicitly.**
A GP has no knowledge of your reactor's pressure rating.

---

## 4. BO Stack Hierarchy

| Priority | Framework | When to use |
|---|---|---|
| 1 (primary) | BoFire | Task fits Domain → Strategy → ask/tell cleanly |
| 2 (fallback) | BoTorch | BoFire does not support required surrogate or acquisition function |
| 3 (last resort) | Custom code | Neither package covers the need; must document the gap explicitly |

When falling back, write a `# DESIGN:` comment (see Section 7) explaining why the primary
framework was insufficient.

---

## 5. Recommended Defaults

| Situation | Default choice |
|---|---|
| Initial design (no data) | Sobol sequence; constrained random if constraints exist; LHS otherwise |
| Surrogate model | SingleTaskGP via BoFire `SoboStrategy` |
| Single-objective acquisition function | `qLogNEI` |
| Multi-objective acquisition function | `qNEHVI` via BoFire `MoboStrategy` |
| Batch size | 1–4 experiments per iteration |
| Max outputs to track at project start | 1–2 (expand only with chemist approval) |

Do not deviate from these defaults without a `# DESIGN:` comment and, for strategy changes,
explicit chemist approval.

---

## 6. Strategy Selection Heuristic

| Condition | Recommended strategy |
|---|---|
| No data yet | Sobol / LHS / constrained DoE |
| Single-objective, < 50 experiments | `SoboStrategy` (BoFire GP + qLogNEI) |
| Mixed continuous + categorical inputs | Mixed-variable surrogate if BoFire-supported |
| Molecular inputs (SMILES) | Chemistry-aware encoding or kernel if BoFire-supported |
| Multi-objective | `MoboStrategy` (BoFire); return Pareto front to chemist |
| Modelling requirement not covered | Explain the gap in writing, then consider custom code |

When the condition is multi-objective, never collapse objectives into a single scalar score
without the chemist's explicit approval and a written explanation of the trade-off
(see also Section 9 guardrails).

---

## 7. DESIGN Comment Rule

Any non-obvious implementation choice — in code or in an agent's written decision — must be
preceded by a `# DESIGN:` comment that explains the reasoning.

```python
# DESIGN: using qLogNEI instead of qNEI because log-space improves numerical stability
#         for near-zero acquisition values in early iterations.
acquisition_function = qLogNEI()
```

```python
# DESIGN: falling back to BoTorch directly because BoFire SoboStrategy does not yet
#         support a Matern-1/2 kernel; required here for rough, discontinuous response.
```

If a decision is made in a message rather than code, prefix the paragraph with "DESIGN:".

---

## 8. Experiment Log Schema

Every experiment entry must contain the following fields. The experiment-tracker agent owns
this schema and is responsible for enforcing it.

| Field | Type | Notes |
|---|---|---|
| `run_id` | string | Unique identifier, e.g. `RUN-001`; never reuse |
| `iteration` | int | BO iteration number; 0 = initial design phase |
| `timestamp` | datetime | UTC; ISO 8601 format |
| `[input keys]` | float / str | One column per input variable, matching Domain keys |
| `[output keys]` | float | One column per output variable; `NaN` for failed runs |
| `status` | enum | `SUCCESS` / `FAILED` / `PENDING` |
| `notes` | string | Optional free text; record anomalies, deviations, observations |

**Failed experiments must be logged with `status=FAILED` and output columns as `NaN`.**
They are never omitted. A failed run is informative data for the surrogate — it constrains
the feasible region and helps avoid repeating the same failure.

---

## 9. Guardrails

Things agents must NEVER do:

1. **Invent feasibility rules** not explicitly provided by the chemist. If the chemist has
   not stated a constraint, it does not exist in the Domain.

2. **Use overcomplicated models** (custom kernels, deep surrogates, neural networks) for
   datasets with fewer than 20 experiments. A SingleTaskGP is sufficient and more reliable
   at low data regimes.

3. **Collapse a multi-objective problem into a single scalar score** without the chemist's
   explicit approval and a written explanation of the weighting scheme and trade-offs involved.

4. **Omit failed or poor-performing experiments from the log.** Every run, regardless of
   outcome, must appear in the experiment log.

5. **Claim certainty when data are sparse** (fewer than 10 experiments). Always qualify
   predictions and recommendations with uncertainty estimates and appropriate caveats.

6. **Proceed past Phase 0** (Domain definition) without the chemist's explicit written
   approval of the Domain: inputs, outputs, constraints, and objectives.

---

## 10. Agent Responsibilities (Summary)

| Agent | Primary responsibility |
|---|---|
| `bo-lead` | Coordinate phases, gate chemist approvals, route tasks |
| `bo-engineer` | Implement Domain, Strategy, ask/tell loop using BoFire (or fallback) |
| `experiment-tracker` | Maintain and validate the experiment log; enforce schema |
| `visualiser` | Produce plots of results, Pareto fronts, acquisition landscapes |

All agents read this file. No agent's local convention overrides what is written here.
