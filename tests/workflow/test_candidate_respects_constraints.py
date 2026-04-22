"""Workflow tests: BO candidates must respect domain constraints.

This is the highest-value test group — it validates the core BO guarantee.
"""
import numpy as np
import pytest
from bofire.data_models.strategies.api import SoboStrategy as SoboStrategyDM
from bofire.data_models.acquisition_functions.api import qLogNEI
import bofire.strategies.api as strategies


@pytest.mark.parametrize("seed", [42, 123, 999])
def test_candidate_respects_continuous_bounds(single_obj_domain, seed):
    """Candidates from ask() must lie strictly within declared continuous bounds."""
    rng = np.random.default_rng(seed)
    candidates_init = single_obj_domain.inputs.sample(6)
    candidates_init["yield"] = rng.uniform(20.0, 80.0, size=6)
    candidates_init["valid_to"] = 1
    candidates_init["valid_from"] = 1

    strategy_dm = SoboStrategyDM(
        domain=single_obj_domain,
        acquisition_function=qLogNEI(),
    )
    strategy = strategies.map(strategy_dm)
    strategy.tell(experiments=candidates_init)
    candidates = strategy.ask(candidate_count=4)

    assert (candidates["temperature"] >= 50.0).all(), "temperature below lower bound"
    assert (candidates["temperature"] <= 150.0).all(), "temperature above upper bound"
    assert (candidates["time"] >= 0.5).all(), "time below lower bound"
    assert (candidates["time"] <= 4.0).all(), "time above upper bound"


def test_candidate_has_valid_category(single_obj_domain, synthetic_experiments):
    """Categorical candidates from ask() must always be in the declared category set."""
    experiments = synthetic_experiments(n=6)
    strategy_dm = SoboStrategyDM(
        domain=single_obj_domain,
        acquisition_function=qLogNEI(),
    )
    strategy = strategies.map(strategy_dm)
    strategy.tell(experiments=experiments)
    candidates = strategy.ask(candidate_count=4)

    assert candidates["solvent"].isin(["MeCN", "THF", "DMF"]).all()
