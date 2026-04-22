"""Unit tests for domain validation — invalid inputs should raise clear errors."""
import pytest
import pandas as pd
import numpy as np
from bofire.data_models.domain.api import Domain
from bofire.data_models.features.api import (
    ContinuousInput, CategoricalInput, ContinuousOutput,
)
from bofire.data_models.objectives.api import MaximizeObjective
from pydantic import ValidationError


def test_output_without_objective():
    """ContinuousOutput without explicit objective defaults to MaximizeObjective in
    bofire 0.3.x — this test documents that the default is not None."""
    out = ContinuousOutput(key="yield")
    # In bofire 0.3.x the default objective is MaximizeObjective(w=1.0, bounds=[0,1])
    assert out.objective is not None, (
        "Expected a default objective; got None. "
        "If this version returns None, the strategy creation test below will catch it."
    )


def test_experiments_missing_output_column(single_obj_domain):
    """tell() with a DataFrame that is missing the output column must raise."""
    from bofire.data_models.strategies.api import SoboStrategy as SoboStrategyDM
    from bofire.data_models.acquisition_functions.api import qLogNEI
    import bofire.strategies.api as strategies

    experiments = pd.DataFrame({
        "temperature": [80.0, 90.0, 100.0],
        "time": [1.0, 2.0, 3.0],
        "solvent": ["MeCN", "THF", "DMF"],
        "valid_to": [1, 1, 1],
        "valid_from": [1, 1, 1],
        # "yield" column intentionally omitted
    })

    strategy_dm = SoboStrategyDM(
        domain=single_obj_domain,
        acquisition_function=qLogNEI(),
    )
    strategy = strategies.map(strategy_dm)

    with pytest.raises((KeyError, ValueError)):
        strategy.tell(experiments=experiments)


def test_continuous_input_inverted_bounds():
    """ContinuousInput with max < min must raise a validation error."""
    with pytest.raises((ValueError, ValidationError)):
        ContinuousInput(key="temperature", bounds=[150.0, 50.0])


def test_categorical_input_empty_categories():
    """CategoricalInput with an empty category list must raise a validation error."""
    with pytest.raises((ValueError, ValidationError)):
        CategoricalInput(key="solvent", categories=[])
