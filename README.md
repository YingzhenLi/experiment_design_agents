# Minimum Chemistry BO Agent System

A minimum markdown-based agent system for Bayesian optimisation in chemistry experiment design. Four agents, BoFire-first, supports closed-loop and offline workflows.

---

## What it does

You describe your chemistry optimisation problem (variables, objectives, constraints, budget). The `bo-lead` agent reads your brief, formalises the domain, and runs a Bayesian optimisation campaign — proposing experiments, updating a surrogate model as results come in, and returning the best conditions with a runnable BoFire script.

**Two workflow modes:**
- **Closed-loop:** agent proposes → you run experiments → you report results → repeat
- **Offline:** provide an existing dataset → agent fits surrogate → returns ranked recommendations

---

## Agent roster

| Agent | Role |
|-------|------|
| `bo-lead` | Coordinator. Manages problem setup, BO loop, chemist communication, stopping, and final report. |
| `bo-engineer` | BO specialist. Formalises the Domain, selects strategy, runs ask/tell, produces runnable code. |
| `experiment-tracker` | Log keeper. Maintains the immutable experiment log including failures. |
| `visualiser` | Plots. Produces convergence curves, Pareto fronts, and response plots on demand. |

---

## Quick start

**1. Prerequisites**
```bash
pip install bofire botorch matplotlib pytest
```
Python ≥ 3.10 required.

**2. Create a new project**
```bash
./scripts/new_project.sh
```
This copies `workspace/template_project/` into `workspace/current/` so you can fill in a brief and start a campaign.

**3. Fill in your brief**
Edit `workspace/current/user_brief.md` with your variables, objectives, constraints, and budget.

**4. Start the campaign**
In Claude Code, activate the `bo-lead` agent. It will ask two Pre-0 questions, then read your brief and begin.

---

## Monitoring progress

- `workspace/current/bo_state.md` — live loop state (iteration, best observed, stopping rule)
- `workspace/current/user_comms/iteration_N_status.md` — brief status after each iteration
- `workspace/current/outputs/plots/` — convergence curves and response plots
- `workspace/current/experiment_log.md` — full experiment history

---

## Workflow

```
Pre-0  →  Phase 0  →  Phase 1 (loop)  →  Phase 2
Ask       Domain       ask/tell            Confirm
mode      approval     propose→run         best +
& brief   gate         →update→repeat      report
```

---

## Directory structure

```
system/
  agents/           bo-lead, bo-engineer, experiment-tracker, visualiser
  protocols/        bo-loop-protocol, user-dialogue, audit-log
  conventions/      chemistry-conventions
  templates/        user-brief-template, project-status-template
workspace/
  current/          active campaign created from template_project (gitignored)
  template_project/ sample project copied by scripts/new_project.sh
scripts/
  new_project.sh
  archive_project.sh
tests/
  unit/             domain validation, mode routing, history append
  workflow/         tell/ask loop, constraints, wait state, gates
  e2e/              single-objective and multi-objective smoke tests
```

---

## License

MIT
