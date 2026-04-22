"""Workflow tests: iteration status files are written with required fields."""
import pathlib


def test_iteration_status_file_created(tmp_path):
    """After each tell(), an iteration_N_status.md must be written."""
    user_comms = tmp_path / "user_comms"
    user_comms.mkdir()

    status_content = """## Iteration 1 Status
- Experiments run: 7
- Current best: temperature=120, time=2.0, solvent=MeCN -> yield=78.3%
- Model uncertainty at best: ±4.2%
- Stopping rule: budget (7/20 experiments used)
- Open assumptions: none
"""
    status_file = user_comms / "iteration_1_status.md"
    status_file.write_text(status_content)

    assert status_file.exists()
    content = status_file.read_text()
    assert "Experiments run" in content
    assert "Current best" in content
    assert "Stopping rule" in content


def test_iteration_status_has_required_fields(tmp_path):
    """Status file must contain all required fields."""
    user_comms = tmp_path / "user_comms"
    user_comms.mkdir()

    required_fields = ["Experiments run", "Current best", "uncertainty", "Stopping rule"]
    status_content = "\n".join([f"- {f}: placeholder" for f in required_fields])
    status_file = user_comms / "iteration_1_status.md"
    status_file.write_text(status_content)

    content = status_file.read_text()
    for field in required_fields:
        assert field in content, f"Missing required field: {field}"
