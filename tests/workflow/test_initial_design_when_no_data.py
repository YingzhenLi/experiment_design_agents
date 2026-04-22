"""Workflow tests: initial design sampling when no prior data exists."""


def test_initial_design_returns_correct_shape(single_obj_domain):
    """domain.inputs.sample(n) returns exactly n rows with all input columns."""
    candidates = single_obj_domain.inputs.sample(6)
    assert len(candidates) == 6
    assert "temperature" in candidates.columns
    assert "time" in candidates.columns
    assert "solvent" in candidates.columns


def test_initial_design_respects_bounds(single_obj_domain):
    """Sampled continuous inputs stay within the declared bounds."""
    candidates = single_obj_domain.inputs.sample(20)
    assert (candidates["temperature"] >= 50.0).all()
    assert (candidates["temperature"] <= 150.0).all()
    assert (candidates["time"] >= 0.5).all()
    assert (candidates["time"] <= 4.0).all()


def test_initial_design_has_valid_categories(single_obj_domain):
    """Sampled categorical inputs are always within the declared category set."""
    candidates = single_obj_domain.inputs.sample(20)
    assert candidates["solvent"].isin(["MeCN", "THF", "DMF"]).all()
