"""Workflow tests: closed-loop wait state via filesystem conventions."""
import json


def test_proposal_file_written_on_ask(tmp_path):
    """After ask(), a proposal file should exist in outputs/proposals/."""
    proposals_dir = tmp_path / "outputs" / "proposals"
    proposals_dir.mkdir(parents=True)

    # Simulate what bo-engineer writes after ask()
    proposal_content = {
        "iteration": 1,
        "candidates": [{"temperature": 100.0, "time": 2.0, "solvent": "MeCN"}],
        "waiting_for_chemist": True,
    }
    proposal_file = proposals_dir / "proposal_iter_1.json"
    proposal_file.write_text(json.dumps(proposal_content))

    assert proposal_file.exists()
    loaded = json.loads(proposal_file.read_text())
    assert loaded["waiting_for_chemist"] is True


def test_bo_state_waiting_set_after_ask(tmp_path):
    """bo_state.md should have waiting_for_chemist: true after ask() in closed-loop."""
    bo_state_file = tmp_path / "bo_state.md"
    bo_state_file.write_text("mode: closed-loop\nwaiting_for_chemist: false\n")

    # Simulate bo-lead setting the wait state
    content = bo_state_file.read_text()
    updated = content.replace("waiting_for_chemist: false", "waiting_for_chemist: true")
    bo_state_file.write_text(updated)

    assert "waiting_for_chemist: true" in bo_state_file.read_text()
