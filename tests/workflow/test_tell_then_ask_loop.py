"""Workflow tests: tell -> ask cycle returns valid candidates."""
from bofire.data_models.strategies.api import SoboStrategy as SoboStrategyDM
from bofire.data_models.acquisition_functions.api import qLogNEI
import bofire.strategies.api as strategies


def test_tell_then_ask_returns_candidate(single_obj_domain, synthetic_experiments):
    """After telling the strategy 6 experiments, ask() returns 1 candidate."""
    experiments = synthetic_experiments(n=6)
    strategy_dm = SoboStrategyDM(
        domain=single_obj_domain,
        acquisition_function=qLogNEI(),
    )
    strategy = strategies.map(strategy_dm)
    strategy.tell(experiments=experiments)
    candidates = strategy.ask(candidate_count=1)

    assert len(candidates) == 1
    assert "temperature" in candidates.columns


def test_ask_returns_multiple_candidates(single_obj_domain, synthetic_experiments):
    """ask(candidate_count=3) returns exactly 3 candidates."""
    experiments = synthetic_experiments(n=8)
    strategy_dm = SoboStrategyDM(
        domain=single_obj_domain,
        acquisition_function=qLogNEI(),
    )
    strategy = strategies.map(strategy_dm)
    strategy.tell(experiments=experiments)
    candidates = strategy.ask(candidate_count=3)

    assert len(candidates) == 3
