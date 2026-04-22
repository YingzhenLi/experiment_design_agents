# Test Suite

Tests validate that the BoFire patterns used by the agents work correctly.
They also serve as executable documentation of expected behaviour.

## Running tests
```bash
pip install -r requirements-test.txt
pytest tests/ -v
```

## Test groups

| Group | Files | What they test |
|-------|-------|----------------|
| unit/ | test_domain_validation, test_mode_routing, test_experiment_history_append | Input validation, mode routing, log schema |
| workflow/ | test_initial_design_when_no_data, test_tell_then_ask_loop, test_candidate_respects_constraints, test_closed_loop_wait_state, test_assumption_gate_blocks_bo, test_iteration_status_written | BO loop correctness, constraint satisfaction, wait states |
| e2e/ | test_single_objective_happy_path, test_multi_objective_happy_path | Full campaign cycles |

## Priority order (from system_test.md)
1. test_domain_validation
2. test_initial_design_when_no_data
3. test_tell_then_ask_loop
4. test_candidate_respects_constraints
5. test_closed_loop_wait_state

## Out of scope
Surrogate accuracy, custom kernel validation, uncertainty calibration, runtime optimisation.
