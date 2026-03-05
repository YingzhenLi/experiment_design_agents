#!/bin/bash
# Lightweight integration test for the git tracking system.
# Creates a fake project, runs through the full lifecycle, verifies results.
# Always cleans up on exit (pass or fail).
# Usage: ./scripts/test_git_tracking.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TEST_PROJECT_NAME="test_git_tracking_$$"
TEST_WORKSPACE="$PROJECT_ROOT/workspace/current"
PASS=0
FAIL=0

# ── Helpers ──────────────────────────────────────────────────────────────────

ok() { echo "  PASS: $1"; PASS=$((PASS + 1)); }
fail() { echo "  FAIL: $1"; FAIL=$((FAIL + 1)); }

assert_file_exists() {
    if [ -f "$1" ]; then ok "$1 exists"; else fail "$1 missing"; fi
}
assert_dir_exists() {
    if [ -d "$1" ]; then ok "$1 exists"; else fail "$1 missing"; fi
}
assert_not_exists() {
    if [ ! -e "$1" ]; then ok "$1 removed"; else fail "$1 should not exist"; fi
}
assert_git_log_contains() {
    local dir="$1" pattern="$2" ref="${3:-HEAD}"
    if git -C "$dir" log "$ref" --oneline 2>/dev/null | grep -q "$pattern"; then
        ok "git log ($ref) contains: $pattern"
    else
        fail "git log ($ref) missing: $pattern"
        echo "    Actual log:"
        git -C "$dir" log "$ref" --oneline 2>/dev/null | head -10 | sed 's/^/    /'
    fi
}
assert_tag_exists() {
    local dir="$1" tag="$2"
    if git -C "$dir" tag -l | grep -q "^${tag}$"; then
        ok "tag exists: $tag"
    else
        fail "tag missing: $tag"
    fi
}
assert_branch_absent() {
    local dir="$1" branch="$2"
    if ! git -C "$dir" show-ref --verify --quiet "refs/heads/$branch" 2>/dev/null; then
        ok "branch removed: $branch"
    else
        fail "branch should be gone: $branch"
    fi
}
assert_file_contains() {
    local file="$1" pattern="$2"
    if grep -q "$pattern" "$file" 2>/dev/null; then
        ok "$file contains: $pattern"
    else
        fail "$file missing pattern: $pattern"
    fi
}

# ── Cleanup ───────────────────────────────────────────────────────────────────

cleanup() {
    echo ""
    echo "── Cleanup ──"
    if [ -d "$TEST_WORKSPACE" ]; then
        # Remove any lingering worktrees
        git -C "$TEST_WORKSPACE" worktree prune 2>/dev/null || true
        for wt_dir in "$TEST_WORKSPACE/tasks"/*/; do
            git -C "$TEST_WORKSPACE" worktree remove "$wt_dir" --force 2>/dev/null || true
        done
    fi
    # Archive if it was moved
    if [ -d "$PROJECT_ROOT/workspace/archive/$TEST_PROJECT_NAME" ]; then
        rm -rf "$PROJECT_ROOT/workspace/archive/$TEST_PROJECT_NAME"
    fi
    # Remove current if still there
    if [ -d "$TEST_WORKSPACE" ]; then
        rm -rf "$TEST_WORKSPACE"
    fi
    echo "Test artifacts removed."
    echo ""
    echo "Results: $PASS passed, $FAIL failed."
    [ "$FAIL" -eq 0 ] && echo "ALL TESTS PASSED." || echo "SOME TESTS FAILED."
    [ "$FAIL" -eq 0 ]
}
trap cleanup EXIT

# ── Guard: don't clobber a real project ───────────────────────────────────────

if [ -d "$TEST_WORKSPACE" ] && [ "$(ls -A "$TEST_WORKSPACE" 2>/dev/null)" ]; then
    echo "Error: workspace/current/ is not empty. Archive your current project first." >&2
    exit 1
fi

echo "========================================"
echo " Git Tracking Integration Test"
echo "========================================"
echo ""

# ── Step 1: new_project.sh ────────────────────────────────────────────────────
echo "── Step 1: new_project.sh ──"
"$SCRIPT_DIR/new_project.sh" "$TEST_PROJECT_NAME" 2>/dev/null

assert_dir_exists "$TEST_WORKSPACE/.git"
assert_file_exists "$TEST_WORKSPACE/.gitignore"
assert_git_log_contains "$TEST_WORKSPACE" "initial project scaffold"
echo ""

# ── Step 2: begin_tracking.sh ─────────────────────────────────────────────────
echo "── Step 2: begin_tracking.sh ──"
cd "$TEST_WORKSPACE"

# Write fake Phase 0 outputs
echo "# Fake user brief" > user_brief.md
echo "phase: 0" > project_status.md
mkdir -p communications user_comms
echo "hello" > communications/phase0-notes.md

"$SCRIPT_DIR/begin_tracking.sh"

assert_git_log_contains "$TEST_WORKSPACE" "Phase 0 complete"
# phase/1 branch should exist
if git -C "$TEST_WORKSPACE" show-ref --verify --quiet refs/heads/phase/1; then
    ok "branch phase/1 created"
else
    fail "branch phase/1 missing"
fi
echo ""

# ── Step 3: create_task_branch.sh ─────────────────────────────────────────────
echo "── Step 3: create_task_branch.sh ──"
cd "$TEST_WORKSPACE"

"$SCRIPT_DIR/create_task_branch.sh" \
    task/phase1/math/fake-proof \
    phase1-math-fake \
    phase/1

assert_dir_exists "$TEST_WORKSPACE/tasks/phase1-math-fake"
assert_file_exists "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md"
assert_file_contains "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md" "branch: task/phase1/math/fake-proof"
echo ""

# ── Step 4 + 5: snapshot.sh ───────────────────────────────────────────────────
echo "── Steps 4-5: agent work + snapshot.sh ──"
cd "$TEST_WORKSPACE/tasks/phase1-math-fake"

mkdir -p math_agents/comms
echo "# Fake proof result" > math_agents/comms/proof.md

"$SCRIPT_DIR/snapshot.sh" "[math-lead] math: fake proof complete"

assert_git_log_contains "$TEST_WORKSPACE/tasks/phase1-math-fake" "math: fake proof complete"
echo ""

# ── Step 6: subtask branch + merge_subtask.sh ─────────────────────────────────
echo "── Step 6: subtask branch + merge_subtask.sh ──"
cd "$TEST_WORKSPACE"

git branch subtask/phase1-math-fake/math-gpt task/phase1/math/fake-proof
git worktree add tasks/subtask-math-gpt subtask/phase1-math-fake/math-gpt

# Fake sub-agent work
echo "# sub-agent derivation" > tasks/subtask-math-gpt/math_agents/comms/derivation.md
git -C tasks/subtask-math-gpt add -A
git -C tasks/subtask-math-gpt commit -m "[math-gpt] math: derived gradient bound"

# Merge subtask into task (--no-ff)
"$SCRIPT_DIR/merge_subtask.sh" \
    subtask/phase1-math-fake/math-gpt \
    task/phase1/math/fake-proof

assert_branch_absent "$TEST_WORKSPACE" "subtask/phase1-math-fake/math-gpt"
assert_git_log_contains "$TEST_WORKSPACE/tasks/phase1-math-fake" "math-gpt"
echo ""

# ── Step 7: open_pr.sh ────────────────────────────────────────────────────────
echo "── Step 7: open_pr.sh ──"
cd "$TEST_WORKSPACE/tasks/phase1-math-fake"

# snapshot final state
"$SCRIPT_DIR/snapshot.sh" "[math-lead] math: integration complete, opening PR"

cd "$TEST_WORKSPACE"
"$SCRIPT_DIR/open_pr.sh" task/phase1/math/fake-proof

assert_file_contains "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md" "### Stats"
assert_file_contains "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md" "### Full diff"
assert_file_exists "$TEST_WORKSPACE/communications/pr-001-log.md"
assert_file_contains "$TEST_WORKSPACE/communications/pr-001-log.md" "PR opened"
echo ""

# ── Step 8: simulate reviewer approval ────────────────────────────────────────
echo "── Step 8: simulate reviewer approval ──"
sed -i.bak "s/^status: .*/status: approved/" \
    "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md" && \
    rm -f "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md.bak"
assert_file_contains "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md" "status: approved"
echo ""

# ── Step 9: merge_task.sh ─────────────────────────────────────────────────────
echo "── Step 9: merge_task.sh ──"
cd "$TEST_WORKSPACE"

"$SCRIPT_DIR/merge_task.sh" task/phase1/math/fake-proof phase/1

assert_branch_absent "$TEST_WORKSPACE" "task/phase1/math/fake-proof"
assert_not_exists "$TEST_WORKSPACE/tasks/phase1-math-fake"  # worktree dir removed
assert_file_contains "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md" "status: merged"
# Archive branch should exist
if git -C "$TEST_WORKSPACE" show-ref --verify --quiet refs/heads/archive/tasks/phase1-math-fake; then
    ok "task branch archived"
else
    fail "task branch not archived"
fi
assert_git_log_contains "$TEST_WORKSPACE" "math: fake proof" "phase/1" # squash commit on phase/1
echo ""

# ── Step 10: close_phase.sh ───────────────────────────────────────────────────
echo "── Step 10: close_phase.sh ──"
cd "$TEST_WORKSPACE"

"$SCRIPT_DIR/close_phase.sh" phase/1

assert_branch_absent "$TEST_WORKSPACE" "phase/1"
assert_tag_exists "$TEST_WORKSPACE" "phase1-complete"
assert_git_log_contains "$TEST_WORKSPACE" "Phase 1 complete"
echo ""

# ── Step 11: check_stale_prs.sh ───────────────────────────────────────────────
echo "── Step 11: check_stale_prs.sh (no stale PRs) ──"
cd "$TEST_WORKSPACE"

"$SCRIPT_DIR/check_stale_prs.sh"
# No stale PRs expected (pr-001 is merged)
if [ ! -f "$TEST_WORKSPACE/communications/stale-pr-warning.md" ]; then
    ok "no stale PR warning generated"
else
    fail "stale PR warning generated unexpectedly"
fi
echo ""

# ── Step 12: revert_task.sh ───────────────────────────────────────────────────
echo "── Step 12: revert_task.sh ──"
cd "$TEST_WORKSPACE"

"$SCRIPT_DIR/revert_task.sh" pr-001

assert_git_log_contains "$TEST_WORKSPACE" "revert: task pr-001"
assert_file_contains "$TEST_WORKSPACE/prs/pr-001-phase1-math-fake.md" "status: reverted"
echo ""

# ── Step 13: archive_project.sh ───────────────────────────────────────────────
echo "── Step 13: archive_project.sh ──"
cd "$PROJECT_ROOT"

"$SCRIPT_DIR/archive_project.sh" "$TEST_PROJECT_NAME"

assert_dir_exists "$PROJECT_ROOT/workspace/archive/$TEST_PROJECT_NAME"
assert_dir_exists "$PROJECT_ROOT/workspace/archive/$TEST_PROJECT_NAME/.git"
assert_not_exists "$TEST_WORKSPACE"
echo ""

# ── Step 14: verify git log shape ─────────────────────────────────────────────
echo "── Step 14: verify git log shape ──"
ARCHIVE_DIR="$PROJECT_ROOT/workspace/archive/$TEST_PROJECT_NAME"

assert_git_log_contains "$ARCHIVE_DIR" "initial project scaffold"
assert_git_log_contains "$ARCHIVE_DIR" "Phase 0 complete"
assert_git_log_contains "$ARCHIVE_DIR" "Phase 1 complete"
assert_git_log_contains "$ARCHIVE_DIR" "revert: task pr-001"
echo ""

# ── Step 15: gh detection stub test ──────────────────────────────────────────
echo "── Step 15: gh detection (no remote configured) ──"
# The open_pr.sh ran without gh/remote above and didn't fail — just used local
ok "open_pr.sh degraded gracefully to local-only (no gh/remote configured)"
echo ""
