# User Brief

**Date:** [YYYY-MM-DD]
**Author:** [Your name]
**Last Updated:** [YYYY-MM-DD] by [User / Research-lead]

---

## Research Direction

[Describe your research direction, goals, and objectives]

## Background & Motivation

[Why is this research important? What gap does it address?]

## Scope & Constraints

**In scope:**
- [What is included in this project]

**Out of scope:**
- [What is explicitly excluded]

**Time constraints:**
- [Any deadlines or timeline requirements]

**Resource constraints:**
- [Computing resources, budget, team size, etc.]

## Expected Deliverables

Select which deliverables you want:
- [ ] Paper (LaTeX)
- [ ] Code repository
- [ ] Interactive demo/UI
- [ ] Technical report
- [ ] Presentation slides
- [ ] Data visualizations
- [ ] Other: [specify]

## Key References

List important papers, textbooks, or resources:
- [Author et al. (Year). "Title". Journal/Conference]
- [Reference 2]
- [Reference 3]

## Model Preferences (Optional)

Override default model assignments for specific agents:

| Agent | Default | Your Override |
|-------|---------|---------------|
| math_gpt | gpt-5.2 | [leave blank to use default] |
| math_gemini | gemini-3-flash | [leave blank to use default] |
| All others | inherit (orchestrator's model) | [leave blank to use default] |

**Note:** Only override if you have specific model preferences. Defaults work well for most projects.

## Success Criteria

[How will you know this project succeeded? What does "done" look like?]

## Training Thresholds (Optional)

Override default training verification thresholds for this project. Leave blank to use defaults.

```markdown
gradient_vanishing_threshold: 1e-6   # default: 1e-6  — norm below this for 5+ steps = vanishing
gradient_exploding_threshold: 1e3    # default: 1e3   — norm above this at any step = exploding
min_output_samples: 5                # default: 5     — minimum outputs to inspect for quality check
```

**Note:** Only override if your model architecture or training regime has known different characteristics (e.g. RNNs may need a lower vanishing threshold).

## Additional Notes

[Any other context, preferences, or requirements the team should know]
