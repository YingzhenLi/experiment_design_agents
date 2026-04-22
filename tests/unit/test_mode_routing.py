"""Unit tests for BO-lead mode routing (Pre-0 decision logic).

These tests are pure Python — no BoFire dependency required.
"""


def get_mode(user_answer: str) -> str:
    """Simple mode routing logic mirroring bo-lead's Pre-0 decision."""
    answer = user_answer.lower().strip()
    if "closed" in answer:
        return "closed-loop"
    elif "single" in answer or "single-shot" in answer:
        return "offline-single-shot"
    elif "iterative" in answer:
        return "offline-iterative"
    else:
        return "unknown"


def test_closed_loop_routing():
    assert get_mode("closed loop") == "closed-loop"
    assert get_mode("Closed-loop") == "closed-loop"
    assert get_mode("I want closed loop experiments") == "closed-loop"


def test_offline_single_shot_routing():
    assert get_mode("single shot") == "offline-single-shot"
    assert get_mode("Single") == "offline-single-shot"
    assert get_mode("offline single-shot batch") == "offline-single-shot"


def test_offline_iterative_routing():
    assert get_mode("iterative") == "offline-iterative"
    assert get_mode("Iterative campaign") == "offline-iterative"
    assert get_mode("I prefer iterative") == "offline-iterative"


def test_unknown_mode_returns_unknown():
    assert get_mode("random text") == "unknown"
    assert get_mode("") == "unknown"
    assert get_mode("batch design") == "unknown"
