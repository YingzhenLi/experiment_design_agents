# System User Manual

## Prerequisites

```bash
pip install bofire botorch matplotlib pytest
```

- Python >= 3.10
- Claude Code for running agents

---

## Setup (3 steps)

1. Clone the repository
2. Run `./scripts/new_project.sh` — creates `workspace/current/` from the template
3. Edit `workspace/current/user_brief.md` with your problem description

---

## Starting a campaign

Activate `bo-lead` in Claude Code. It asks two Pre-0 questions:

1. **Workflow mode** — closed-loop or offline?
2. **Problem description** — describe your problem, or let it read your `user_brief.md`

After Pre-0, bo-lead reads `user_brief.md`, formalises the domain with bo-engineer, and presents a plan for your approval before any BO runs.

---

## Closed-loop workflow walkthrough

```
Pre-0 -> Phase 0 (domain approval) -> Phase 1 iterations -> Phase 2 (confirm + report)
```

In **Phase 1** each iteration proceeds as follows:

1. bo-lead proposes next experiment(s) with an explanation of why
2. You run the experiment in the lab
3. You report the result — add a file to `user_comms/` or tell bo-lead directly in chat
4. bo-lead updates the surrogate model and proposes the next experiment

Repeat until the stopping criterion is met (see [Stopping](#stopping)).

---

## Offline workflow walkthrough

- Provide the path to your dataset in `user_brief.md`
- bo-lead reads the brief; bo-engineer fits a surrogate on your existing data
- **Single-shot mode**: receive a ranked list of all remaining candidates at once
- **Iterative mode**: step through one batch at a time, reviewing each proposal before continuing

---

## Monitoring progress

| File | What it shows |
|------|---------------|
| `workspace/current/bo_state.md` | Current iteration, best observed value, stopping rule status |
| `workspace/current/user_comms/iteration_N_status.md` | Brief status update after each iteration |
| `workspace/current/experiment_log.md` | Full history of all experiments including failures |
| `workspace/current/outputs/plots/` | Convergence curves, Pareto fronts, response plots |
| `workspace/current/outputs/proposals/` | Each iteration's proposed experiments with reasoning |

---

## Stopping

The campaign stops when any of the following conditions is met:

- **Budget exhausted** — all N experiments have been run
- **Target reached** — the objective value crossed a user-defined threshold
- **Convergence** — no improvement for 3 consecutive iterations (bo-lead confirms with you before stopping)
- **Manual stop** — you send `COMMAND: STOP` in chat

---

## Getting your results

After stopping, bo-lead produces:

- Best condition(s) with predicted values and uncertainty in `outputs/report/final_report.md`
- Pareto front for multi-objective problems
- Runnable Python code in `outputs/code/bo_campaign.py`
- Final plots in `outputs/plots/`

---

## Archiving

```bash
./scripts/archive_project.sh
```

Moves `workspace/current/` to `workspace/archive/project_YYYY-MM-DD_HHMMSS/` so the workspace is clean for the next campaign.

---

## Adding domain constraints

In the **Constraints** section of your `user_brief.md`, list all feasibility rules explicitly:

- **Bounds** are encoded on inputs directly (e.g., `temperature: [50, 150] C`)
- **Mixture constraints**: `"A + B <= 1.0 (solvent ratio)"`
- **Incompatibilities**: `"catalyst X incompatible with solvent DMF"`

The agent will encode these using BoFire constraint types. **Never leave constraints implicit** — if a rule is not written down, the agent cannot enforce it.

---

## Troubleshooting

| Problem | Solution |
|---------|---------|
| Agent proposes infeasible experiments | Check that all constraints are explicitly stated in `user_brief.md` |
| No improvement after many iterations | Consider increasing batch size or broadening the search space |
| BO fails on startup | Ensure BoFire and BoTorch are installed: `pip install bofire botorch` |
| Missing output columns in results | Check that returned results match the output keys defined in `user_brief.md` |
