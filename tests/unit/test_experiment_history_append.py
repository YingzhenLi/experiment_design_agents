"""Unit tests for experiment log immutability and schema correctness.

No BoFire dependency — tests operate on plain pandas DataFrames.
"""
import pandas as pd
import numpy as np
import pytest

REQUIRED_COLUMNS = ["run_id", "iteration", "status", "yield"]


def make_log(n: int = 3) -> pd.DataFrame:
    """Create a minimal experiment log with n rows."""
    return pd.DataFrame({
        "run_id": [f"run_{i}" for i in range(n)],
        "iteration": list(range(n)),
        "status": ["SUCCESS"] * n,
        "yield": np.random.default_rng(0).uniform(20.0, 80.0, size=n),
    })


def test_new_rows_appended_without_modifying_old():
    """Appending new rows must not alter the original rows."""
    log = make_log(3)
    original_values = log.copy()

    new_rows = pd.DataFrame({
        "run_id": ["run_3", "run_4"],
        "iteration": [3, 4],
        "status": ["SUCCESS", "SUCCESS"],
        "yield": [55.0, 62.0],
    })
    updated_log = pd.concat([log, new_rows], ignore_index=True)

    assert len(updated_log) == 5
    # Original rows unchanged
    pd.testing.assert_frame_equal(
        updated_log.iloc[:3].reset_index(drop=True),
        original_values.reset_index(drop=True),
    )


def test_failed_experiment_has_nan_output():
    """A FAILED experiment row must have NaN for the yield output."""
    log = make_log(3)
    failed_row = pd.DataFrame({
        "run_id": ["run_3"],
        "iteration": [3],
        "status": ["FAILED"],
        "yield": [np.nan],
    })
    updated_log = pd.concat([log, failed_row], ignore_index=True)

    failed = updated_log[updated_log["status"] == "FAILED"]
    assert len(failed) == 1
    assert np.isnan(failed["yield"].iloc[0])


def test_schema_preserved_on_append():
    """Appended rows must contain all required columns."""
    log = make_log(3)
    new_rows = pd.DataFrame({
        "run_id": ["run_3"],
        "iteration": [3],
        "status": ["SUCCESS"],
        "yield": [70.0],
    })
    updated_log = pd.concat([log, new_rows], ignore_index=True)

    for col in REQUIRED_COLUMNS:
        assert col in updated_log.columns, f"Required column '{col}' missing after append"


def test_failed_experiment_not_omitted():
    """FAILED rows must be retained in the log — not silently dropped."""
    log = make_log(3)
    failed_row = pd.DataFrame({
        "run_id": ["run_3"],
        "iteration": [3],
        "status": ["FAILED"],
        "yield": [np.nan],
    })
    updated_log = pd.concat([log, failed_row], ignore_index=True)

    assert len(updated_log) == 4, (
        f"Expected 4 rows (3 SUCCESS + 1 FAILED), got {len(updated_log)}"
    )
    assert "FAILED" in updated_log["status"].values
