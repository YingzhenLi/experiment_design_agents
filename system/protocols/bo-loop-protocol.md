# BO Loop Protocol

Defines the ask/tell loop contract that all agents follow.
All agents MUST implement the behaviour described here without deviation.

---

## 1. The Canonical Loop

```
tell(strategy, initial_experiments)
while stopping_condition_not_met:
    candidates = ask(strategy)           # bo-engineer
    log proposal                         # experiment-tracker
    [closed-loop] explain + wait         # bo-lead
    [offline]     query dataset          # bo-engineer
    tell(strategy, new_results)          # bo-engineer
    log results (including failures)     # experiment-tracker
    check stopping rule                  # bo-lead
    emit per-iteration status            # bo-lead
    update convergence plot              # visualiser
```

The BO framework is BoFire (ask/tell abstraction); BoTorch is the fallback
when BoFire cannot construct the required strategy.

---

## 2. Mode-Specific Behaviour

### Closed-loop

After `ask()`, bo-lead MUST perform all of the following steps in order
before halting:

1. Present proposed candidates — print every input variable and its value.
2. Explain WHY each candidate was selected: state the acquisition value and
   summarise the uncertainty reasoning (e.g. exploitation vs exploration).
3. State exactly what measurements are needed, listing each output key by name.
4. Write the full proposal to `outputs/proposals/proposal_iter_N.md`.
5. Set `bo_state.md` field `waiting_for_chemist: true`.
6. HALT — do not call `tell()` or proceed to the next iteration until the
   chemist provides results. No autonomous continuation is permitted.

### Offline — single-shot

Fit the surrogate on the full supplied dataset, rank all remaining candidates
by acquisition value, and return the ranked list. Do not enter an iteration
loop unless the user explicitly requests iterative mode.

### Offline — iterative

Simulate the ask/tell loop against the dataset one batch at a time, treating
each batch as if the experiments were run sequentially. Follow the canonical
loop above, omitting the explain/wait step.

---

## 3. Stopping Rule Conditions

bo-lead evaluates the following conditions after every `tell()`. The loop
terminates as soon as any one condition is satisfied.

| Condition | Trigger |
|-----------|---------|
| Budget exhausted | `experiments_run >= N_budget` |
| Target met (single-objective) | `best_observed_value >= target` |
| Target met (multi-objective) | `hypervolume >= target` |
| Convergence | improvement `< epsilon` for `K` consecutive iterations (default `K=3`, `epsilon=1%` of initial output range) |
| Explicit stop | chemist sends `COMMAND: STOP` |

When convergence is detected but budget remains, bo-lead MUST report the
convergence finding to the user before halting and ask for confirmation.

---

## 4. Per-Iteration Status Format

After each `tell()`, bo-lead writes
`user_comms/iteration_N_status.md` with exactly the following fields:

```
Iteration N, experiments run so far: M

Current best: [input values] → [output value]
Model uncertainty at best point: ±X

Stopping rule status:
  budget:     M / N_budget
  target:     met | not met
  converging: K / 3 iterations without improvement >= epsilon

Open assumptions or data gaps: [bulleted list, or "none"]
```

The file is overwritten each iteration; previous versions are preserved in
git history.

---

## 5. Agent Ownership in the Loop

| Step | Owner |
|------|-------|
| `ask()` | bo-engineer |
| Log proposal | experiment-tracker |
| Explain + wait (closed-loop) | bo-lead |
| Query dataset (offline) | bo-engineer |
| `tell()` | bo-engineer |
| Log results (including failures) | experiment-tracker |
| Check stopping rule | bo-lead |
| Write iteration status | bo-lead |
| Update convergence plot | visualiser |

No agent may perform a step owned by another agent. If a step cannot be
completed (e.g. BoFire raises an error), the owning agent logs the failure
via experiment-tracker and surfaces a blocking message to bo-lead before
proceeding.
