"""E2E smoke test: multi-objective BO campaign cycle."""
import numpy as np
import pytest


def test_multi_objective_returns_pareto_structure(multi_obj_domain):
    """Multi-objective BO should return structured candidates with both output
    prediction columns present — not a single collapsed score."""
    try:
        from bofire.data_models.strategies.api import MoboStrategy as MoboStrategyDM
        import bofire.strategies.api as strategies
    except ImportError:
        pytest.skip("MoboStrategy not available in this BoFire version")

    rng = np.random.default_rng(42)
    seed_data = multi_obj_domain.inputs.sample(8)
    seed_data["yield"] = rng.uniform(20.0, 80.0, size=8)
    seed_data["selectivity"] = rng.uniform(0.3, 0.9, size=8)
    seed_data["valid_to"] = 1
    seed_data["valid_from"] = 1

    strategy_dm = MoboStrategyDM(domain=multi_obj_domain)
    strategy = strategies.map(strategy_dm)
    strategy.tell(experiments=seed_data)

    candidates = strategy.ask(candidate_count=2)

    # Both input columns present
    assert len(candidates) >= 1
    assert "temperature" in candidates.columns
    assert "catalyst" in candidates.columns
    # Both output prediction columns present (Pareto structure, not collapsed)
    assert "yield_pred" in candidates.columns
    assert "selectivity_pred" in candidates.columns


def test_multi_obj_candidates_respect_bounds(multi_obj_domain):
    """Multi-objective candidates must still respect input bounds."""
    try:
        from bofire.data_models.strategies.api import MoboStrategy as MoboStrategyDM
        import bofire.strategies.api as strategies
    except ImportError:
        pytest.skip("MoboStrategy not available in this BoFire version")

    rng = np.random.default_rng(42)
    seed_data = multi_obj_domain.inputs.sample(8)
    seed_data["yield"] = rng.uniform(20.0, 80.0, size=8)
    seed_data["selectivity"] = rng.uniform(0.3, 0.9, size=8)
    seed_data["valid_to"] = 1
    seed_data["valid_from"] = 1

    strategy_dm = MoboStrategyDM(domain=multi_obj_domain)
    strategy = strategies.map(strategy_dm)
    strategy.tell(experiments=seed_data)
    candidates = strategy.ask(candidate_count=4)

    assert (candidates["temperature"] >= 50.0).all()
    assert (candidates["temperature"] <= 150.0).all()
