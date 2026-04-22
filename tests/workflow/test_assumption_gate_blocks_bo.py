"""Workflow tests: assumption gate prevents BO from starting before domain is approved."""


def _can_start_phase1(state: dict) -> bool:
    """Gate check mirroring bo-lead's Phase 1 pre-condition."""
    return state.get("domain_approved", False) is True


def test_domain_not_approved_flag():
    """bo_state domain_approved: false must block Phase 1."""
    bo_state = {"domain_approved": False, "mode": "closed-loop", "iteration": 0}
    assert _can_start_phase1(bo_state) is False


def test_domain_approved_allows_phase1():
    """bo_state domain_approved: true must allow Phase 1."""
    bo_state = {"domain_approved": True, "mode": "closed-loop", "iteration": 0}
    assert _can_start_phase1(bo_state) is True
