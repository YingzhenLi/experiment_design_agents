"""E2E smoke test: full single-objective BO campaign cycle."""
import numpy as np
from bofire.data_models.strategies.api import SoboStrategy as SoboStrategyDM
from bofire.data_models.acquisition_functions.api import qLogNEI
import bofire.strategies.api as strategies


def test_single_objective_full_cycle(single_obj_domain):
    """Full cycle: define domain -> seed -> tell -> ask -> evaluate -> tell -> ask."""
    rng = np.random.default_rng(42)

    # Seed experiments
    seed_data = single_obj_domain.inputs.sample(6)
    seed_data["yield"] = rng.uniform(20.0, 80.0, size=6)
    seed_data["valid_to"] = 1
    seed_data["valid_from"] = 1

    # Set up strategy
    strategy_dm = SoboStrategyDM(
        domain=single_obj_domain,
        acquisition_function=qLogNEI(),
    )
    strategy = strategies.map(strategy_dm)
    strategy.tell(experiments=seed_data)

    # Ask for next experiment
    candidates = strategy.ask(candidate_count=1)
    assert len(candidates) == 1

    # Simulate running the experiment (synthetic result)
    new_result = candidates[["temperature", "time", "solvent"]].copy()
    new_result["yield"] = rng.uniform(40.0, 90.0, size=1)
    new_result["valid_to"] = 1
    new_result["valid_from"] = 1

    # Tell strategy about result — loop continues
    strategy.tell(experiments=new_result)

    # Verify we can ask again
    next_candidates = strategy.ask(candidate_count=1)
    assert len(next_candidates) == 1
