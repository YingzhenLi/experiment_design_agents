# Chemistry BO Campaign Brief

**Project name:** [FILL IN]
**Date:** [FILL IN]
**Chemist:** [FILL IN]

## Workflow Mode
[ ] Closed-loop (I will run experiments as the agent proposes them)
[ ] Offline — single-shot (I have an existing dataset; give me ranked recommendations)
[ ] Offline — iterative (I have an existing dataset; simulate the BO loop step by step)

## Controllable Variables (Inputs)

| Name | Type | Bounds or Categories | Unit | Notes |
|------|------|----------------------|------|-------|
| [e.g. temperature] | continuous | [50, 150] | °C | |
| [e.g. solvent] | categorical | [MeCN, THF, DMF] | — | |
| [FILL IN] | | | | |

## Measured Responses (Outputs)

| Name | Unit | Measurement Method | Notes |
|------|------|--------------------|-------|
| [e.g. yield] | % | HPLC | |
| [FILL IN] | | | |

## Objectives

| Output | Goal | Target Value (if close-to-target) |
|--------|------|-----------------------------------|
| [e.g. yield] | maximize | — |
| [FILL IN] | | |

## Constraints
List all known feasibility rules (hardware limits, incompatible combinations, mixture constraints):
- [e.g. temperature + time ≤ 400 (reactor limit)]
- [e.g. solvent DMF incompatible with catalyst X]
- [none if no constraints]

## Experiment Budget
- Total experiments: [FILL IN]
- Batch size preference: [1 / 2 / 4 / other]
- Initial design size: [leave blank for default: ~10% of budget, min 6]

## Stopping Rule
[ ] Budget exhausted (run all N experiments)
[ ] Target reached: [output] ≥ [value]
[ ] Convergence: no improvement for [3] consecutive iterations
[ ] I will stop manually (send COMMAND: STOP)

## Prior Data
- Existing dataset: [path/to/file.csv or "none"]
- Dataset columns: [list input and output column names, or "matches above"]

## Notes
[Any additional context for the agent]
