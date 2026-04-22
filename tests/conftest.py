"""Shared fixtures for chemistry BO agent system tests."""
import pytest
import pandas as pd
import numpy as np
from bofire.data_models.domain.api import Domain
from bofire.data_models.features.api import (
    ContinuousInput, CategoricalInput, ContinuousOutput,
)
from bofire.data_models.objectives.api import MaximizeObjective, MinimizeObjective


@pytest.fixture
def single_obj_domain():
    """Minimal single-objective domain: temperature + solvent -> yield."""
    temperature = ContinuousInput(key="temperature", bounds=[50.0, 150.0])
    time = ContinuousInput(key="time", bounds=[0.5, 4.0])
    solvent = CategoricalInput(key="solvent", categories=["MeCN", "THF", "DMF"])
    yield_out = ContinuousOutput(
        key="yield",
        objective=MaximizeObjective(w=1.0, bounds=[0.0, 100.0]),
    )
    return Domain.from_lists(
        inputs=[temperature, time, solvent],
        outputs=[yield_out],
        constraints=[],
    )


@pytest.fixture
def multi_obj_domain():
    """Minimal multi-objective domain: temperature + catalyst -> yield + selectivity."""
    temperature = ContinuousInput(key="temperature", bounds=[50.0, 150.0])
    catalyst = CategoricalInput(key="catalyst", categories=["CatA", "CatB", "CatC"])
    yield_out = ContinuousOutput(
        key="yield",
        objective=MaximizeObjective(w=1.0, bounds=[0.0, 100.0]),
    )
    selectivity = ContinuousOutput(
        key="selectivity",
        objective=MaximizeObjective(w=1.0, bounds=[0.0, 1.0]),
    )
    return Domain.from_lists(
        inputs=[temperature, catalyst],
        outputs=[yield_out, selectivity],
        constraints=[],
    )


@pytest.fixture
def synthetic_experiments(single_obj_domain):
    """Generate N synthetic experiments for a single-objective domain."""
    def _make(n=6, seed=42):
        rng = np.random.default_rng(seed)
        domain = single_obj_domain
        candidates = domain.inputs.sample(n)
        candidates["yield"] = rng.uniform(20.0, 80.0, size=n)
        candidates["valid_to"] = 1
        candidates["valid_from"] = 1
        return candidates
    return _make
