# Protocol: Training Verification

Read this file at the start of every task cycle before acting.

## Who Uses This Protocol

experiment-tracker, testing-engineer, hyperparameter-tuner.

## Configurable Thresholds

Default thresholds below can be overridden per project. To override, add a `## Training Thresholds` section to `user_brief.md`:

```markdown
## Training Thresholds
gradient_vanishing_threshold: 1e-7   # default: 1e-6
gradient_exploding_threshold: 500    # default: 1e3
min_output_samples: 10               # default: 5
```

If no overrides are set, use the defaults specified below.

## Three Required Criteria for Training Success

Training is only declared successful when ALL THREE of the following pass:

### Criterion 1: Loss Curve

- Loss must decrease over training and stabilise (converge), not plateau immediately or diverge
- Save a plot of the loss curve to the project outputs directory
- If loss increases after epoch 1 or never decreases: FAIL

### Criterion 2: Gradient Health

- Log gradient norms throughout training (at least every 10 steps)
- **Vanishing threshold (default 1e-6):** gradient norm below this value sustained for more than 5 consecutive steps = FAIL
- **Exploding threshold (default 1e3):** gradient norm above this value at any step = FAIL
- Save gradient norm log to project outputs directory

### Criterion 3: Output Quality

- Sample at least 5 model outputs from the trained model (default; override via `user_brief.md`)
- Inspect qualitatively: are outputs coherent and consistent with the task objective?
- Document what was inspected and the assessment result
- If outputs are incoherent or off-task: FAIL

## On Training Failure

If any criterion fails:

1. Log `ANOMALY` to `audit/full_trace.md`:
   ```
   [TIMESTAMP] [agent-name] [ANOMALY] Training failure: Criterion [1|2|3] failed — [brief description]
   ```
2. Write summary entry to `audit/summary.md`
3. Do NOT report training as successful
4. Escalate to code-lead with failure evidence (which criterion, what was observed)

## Reporting Success

When all three criteria pass:

1. Log `DECISION` to `audit/full_trace.md`:
   ```
   [TIMESTAMP] [agent-name] [DECISION] Training verified successful — all 3 criteria passed
   ```
2. Attach evidence: loss curve path, gradient log path, output sample summary
3. Report to code-lead with evidence attached
