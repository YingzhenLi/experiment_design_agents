# Glossary — Chemistry Bayesian Optimisation

Chemistry BO terms used in this system.

---

## Core Terms

| Term | Definition | Do not confuse with |
|------|------------|---------------------|
| Domain | Full problem specification: inputs + outputs + constraints | Strategy |
| Input | A controllable experimental variable (temperature, catalyst) | Output |
| Output | A measured response (yield, selectivity) — separate from the objective | Objective |
| Objective | A goal attached to an output (maximize yield, minimize impurity) | Output |
| Constraint | A known feasibility rule encoded explicitly before BO starts | Objective |
| Strategy | The method used to propose candidates (DoE, GP-BO, MOBO) | Surrogate |
| Surrogate | The probabilistic model fitted to observed data (GP) | Strategy |
| Acquisition function | Scores candidates by balancing exploration vs exploitation | Surrogate |
| ask | Request next candidate(s) from the strategy | tell |
| tell | Provide new observations to the strategy to update the surrogate | ask |
| Closed-loop | Agent proposes, chemist runs, results fed back in real time | Offline |
| Offline | Agent works from an existing dataset, no new experiments needed | Closed-loop |
| Initial design | Seed experiments before BO starts (Sobol/LHS/DoE) | ask |
| Pareto front | Set of non-dominated solutions in multi-objective BO | Best point |
| Hypervolume | Scalar measure of Pareto front quality used as convergence indicator | Pareto front |
| qLogNEI | Log Noisy Expected Improvement — BoFire default single-objective acquisition | EI, NEI |
| SoboStrategy | BoFire single-objective GP-BO strategy (SingleTaskGP + qLogNEI) | MoboStrategy |
| MoboStrategy | BoFire multi-objective BO strategy (qNEHVI) | SoboStrategy |
| Batch size | Number of experiments proposed per iteration (default 1-4) | Initial design size |
| Convergence | No improvement > epsilon for K consecutive iterations (default K=3) | Budget exhaustion |

---

## Notes on common confusions

**Output vs Objective:** "yield" is the output (what you measure). "maximize yield" is the objective (what you want). BoFire keeps these separate and so do all agents in this system.

**ask vs tell:** ask = "what should I run next?". tell = "here is what I ran and what happened". The BO loop alternates ask/tell.

**Constraint vs Objective:** constraints are hard feasibility rules (must not be violated). Objectives are optimisation goals (maximise/minimise). Do not encode objectives as constraints.
