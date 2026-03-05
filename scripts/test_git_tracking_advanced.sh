#!/bin/bash
# Advanced integration tests for the git tracking system.
# Covers: guard conditions, multi-task workflow, stale PR detection,
# conflict detection, idempotency, and multi-phase workflow.
# Always cleans up on exit (pass or fail).
# Usage: ./scripts/test_git_tracking_advanced.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TEST_PROJECT_NAME="test_advanced_$$"
WS="$PROJECT_ROOT/workspace/current"
PASS=0
FAIL=0

# ── Helpers ───────────────────────────────────────────────────────────────────

ok()   { echo "  PASS: $1"; PASS=$((PASS + 1)); }
fail() { echo "  FAIL: $1"; FAIL=$((FAIL + 1)); }

assert_exits_zero() {
    local label="$1"; shift
    if "$@" 2>/dev/null; then
        ok "$label → exited 0"
    else
        fail "$label → expected exit 0, got non-zero"
    fi
}

assert_exits_nonzero() {
    local label="$1"; shift
    if ! "$@" 2>/dev/null; then
        ok "$label → correctly rejected (non-zero)"
    else
        fail "$label → should have failed but succeeded"
    fi
}

assert_file_exists()    { [ -f "$1" ] && ok "$1 exists"    || fail "$1 missing"; }
assert_file_absent()    { [ ! -f "$1" ] && ok "$1 absent"  || fail "$1 should not exist"; }
assert_dir_exists()     { [ -d "$1" ] && ok "$1 exists"    || fail "$1 missing"; }
assert_not_exists()     { [ ! -e "$1" ] && ok "$1 removed" || fail "$1 should not exist"; }

assert_file_contains() {
    grep -q "$2" "$1" 2>/dev/null \
        && ok   "$(basename "$1") contains: $2" \
        || fail "$(basename "$1") missing:  $2"
}
assert_file_not_contains() {
    ! grep -q "$2" "$1" 2>/dev/null \
        && ok   "$(basename "$1") does not contain: $2" \
        || fail "$(basename "$1") should not contain: $2"
}
assert_git_log_contains() {
    local dir="$1" pattern="$2" ref="${3:-HEAD}"
    git -C "$dir" log "$ref" --oneline 2>/dev/null | grep -q "$pattern" \
        && ok "git log ($ref) contains: $pattern" \
        || { fail "git log ($ref) missing: $pattern"
             git -C "$dir" log "$ref" --oneline 2>/dev/null | head -8 | sed 's/^/    /'; }
}
assert_branch_exists() {
    git -C "$1" show-ref --verify --quiet "refs/heads/$2" 2>/dev/null \
        && ok "branch exists: $2"  || fail "branch missing: $2"
}
assert_branch_absent() {
    ! git -C "$1" show-ref --verify --quiet "refs/heads/$2" 2>/dev/null \
        && ok "branch absent: $2"  || fail "branch should be gone: $2"
}
assert_tag_exists() {
    git -C "$1" tag -l | grep -q "^${2}$" \
        && ok "tag exists: $2" || fail "tag missing: $2"
}

# Helper: commit a file to a worktree using snapshot.sh
commit_in_worktree() {
    local worktree="$1" file_rel="$2" content="$3" message="$4"
    mkdir -p "$(dirname "$worktree/$file_rel")"
    echo "$content" > "$worktree/$file_rel"
    (cd "$worktree" && "$SCRIPT_DIR/snapshot.sh" "$message" 2>/dev/null)
}

# Helper: approve a PR and merge it
approve_and_merge() {
    local pr_file="$1" task_branch="$2" phase_branch="$3"
    sed -i.bak "s/^status: .*/status: approved/" "$pr_file" && rm -f "${pr_file}.bak"
    cd "$WS"
    "$SCRIPT_DIR/merge_task.sh" "$task_branch" "$phase_branch" 2>/dev/null
}

# ── Cleanup ───────────────────────────────────────────────────────────────────

cleanup() {
    echo ""
    echo "── Cleanup ──"
    if [ -d "$WS" ]; then
        git -C "$WS" worktree prune 2>/dev/null || true
        for d in "$WS/tasks"/*/; do
            [ -d "$d" ] && (git -C "$WS" worktree remove "$d" --force 2>/dev/null || rm -rf "$d")
        done
        rm -rf "$WS"
    fi
    rm -rf "$PROJECT_ROOT/workspace/archive/$TEST_PROJECT_NAME"
    echo "Test artifacts removed."
    echo ""
    echo "Results: $PASS passed, $FAIL failed."
    [ "$FAIL" -eq 0 ] && echo "ALL TESTS PASSED." || echo "SOME TESTS FAILED."
    [ "$FAIL" -eq 0 ]
}
trap cleanup EXIT

# ── Guard ─────────────────────────────────────────────────────────────────────

if [ -d "$WS" ] && [ "$(ls -A "$WS" 2>/dev/null)" ]; then
    echo "Error: workspace/current/ is not empty. Archive your project first." >&2
    exit 1
fi

echo "=============================================="
echo " Git Tracking Advanced Tests"
echo "=============================================="
echo ""

# ── Shared setup ──────────────────────────────────────────────────────────────

"$SCRIPT_DIR/new_project.sh" "$TEST_PROJECT_NAME" 2>/dev/null
echo "# Phase 0 brief" > "$WS/user_brief.md"
cd "$WS"
"$SCRIPT_DIR/begin_tracking.sh" 2>/dev/null

# ══════════════════════════════════════════════════════════════════════════════
# PART 1 — Guard conditions (scripts must reject bad inputs)
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 1: Guard conditions ──"
echo ""

# 1. snapshot.sh — bad message format (no brackets)
assert_exits_nonzero \
    "snapshot.sh rejects message without [agent] brackets" \
    "$SCRIPT_DIR/snapshot.sh" "no brackets here: bad"

# 2. snapshot.sh — bad message format (no colon)
assert_exits_nonzero \
    "snapshot.sh rejects message without colon separator" \
    "$SCRIPT_DIR/snapshot.sh" "[math-lead] no colon in this message"

# 3. snapshot.sh — nothing to commit exits 0 (not an error)
assert_exits_zero \
    "snapshot.sh exits 0 when nothing to commit" \
    "$SCRIPT_DIR/snapshot.sh" "[math-lead] math: nothing here"

# 4. snapshot.sh — nothing to commit does NOT create a new commit
BEFORE=$(git -C "$WS" rev-parse HEAD)
"$SCRIPT_DIR/snapshot.sh" "[math-lead] math: idempotent check" 2>/dev/null || true
AFTER=$(git -C "$WS" rev-parse HEAD)
[ "$BEFORE" = "$AFTER" ] \
    && ok "snapshot.sh: HEAD unchanged when nothing to commit" \
    || fail "snapshot.sh: HEAD advanced unexpectedly"

# 5. create_task_branch.sh — non-existent base branch
assert_exits_nonzero \
    "create_task_branch.sh rejects non-existent base branch" \
    "$SCRIPT_DIR/create_task_branch.sh" "task/phase1/math/test" "guard-slug" "phase/nonexistent"

# 6. push_project.sh — no remote configured
assert_exits_nonzero \
    "push_project.sh fails gracefully without remote" \
    "$SCRIPT_DIR/push_project.sh"

# 7. begin_tracking.sh — idempotent when phase/1 already exists
assert_exits_zero \
    "begin_tracking.sh is idempotent (phase/1 already exists)" \
    "$SCRIPT_DIR/begin_tracking.sh"
assert_branch_exists "$WS" "phase/1"

# 8. merge_task.sh — PR status not approved
"$SCRIPT_DIR/create_task_branch.sh" task/phase1/math/guard-task guard-task phase/1 2>/dev/null
commit_in_worktree \
    "$WS/tasks/guard-task" \
    "math_agents/comms/guard.md" \
    "# guard work" \
    "[math-lead] math: guard task work"
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase1/math/guard-task 2>/dev/null  # status: pending
assert_exits_nonzero \
    "merge_task.sh rejects PR with status: pending" \
    "$SCRIPT_DIR/merge_task.sh" "task/phase1/math/guard-task" "phase/1"

# 9. close_phase.sh — open PR still pending
assert_exits_nonzero \
    "close_phase.sh rejects phase with open pending PRs" \
    "$SCRIPT_DIR/close_phase.sh" "phase/1"

# 10. revert_task.sh — PR not yet merged
assert_exits_nonzero \
    "revert_task.sh rejects non-merged PR" \
    "$SCRIPT_DIR/revert_task.sh" "pr-001"

# Clean up guard task so phase/1 can be closed later
approve_and_merge "$WS/prs/pr-001-guard-task.md" task/phase1/math/guard-task phase/1

# 11. create_task_branch.sh — duplicate slug
"$SCRIPT_DIR/create_task_branch.sh" task/phase1/math/dup-test dup-slug phase/1 2>/dev/null
assert_exits_nonzero \
    "create_task_branch.sh rejects duplicate slug (worktree already exists)" \
    "$SCRIPT_DIR/create_task_branch.sh" "task/phase1/math/dup-test2" "dup-slug" "phase/1"

# Clean up dup-slug task, then close phase/1
commit_in_worktree \
    "$WS/tasks/dup-slug" \
    "math_agents/comms/dup.md" \
    "# dup work" \
    "[math-lead] math: dup task work"
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase1/math/dup-test 2>/dev/null
approve_and_merge "$WS/prs/pr-002-dup-slug.md" task/phase1/math/dup-test phase/1
"$SCRIPT_DIR/close_phase.sh" phase/1 2>/dev/null

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 2 — Multi-task same phase (parallel branches, PR counter)
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 2: Multi-task same phase ──"
echo ""

git -C "$WS" branch phase/2

# Create two parallel task branches from phase/2
"$SCRIPT_DIR/create_task_branch.sh" task/phase2/math/proof-A   phase2-math-A   phase/2 2>/dev/null
"$SCRIPT_DIR/create_task_branch.sh" task/phase2/coding/impl-B  phase2-coding-B phase/2 2>/dev/null

# PR IDs must increment correctly
assert_file_exists "$WS/prs/pr-003-phase2-math-A.md"
assert_file_exists "$WS/prs/pr-004-phase2-coding-B.md"

# Work on both tasks independently (different files — no conflict)
commit_in_worktree \
    "$WS/tasks/phase2-math-A" \
    "math_agents/comms/proofA.md" \
    "# proof A result" \
    "[math-lead] math: proof A complete"

commit_in_worktree \
    "$WS/tasks/phase2-coding-B" \
    "coding_agents/comms/implB.py" \
    "# impl B" \
    "[code-lead] code: impl B complete"

cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase2/math/proof-A   2>/dev/null
"$SCRIPT_DIR/open_pr.sh" task/phase2/coding/impl-B  2>/dev/null

assert_file_contains "$WS/prs/pr-003-phase2-math-A.md"   "status: pending"
assert_file_contains "$WS/prs/pr-004-phase2-coding-B.md" "status: pending"
assert_file_contains "$WS/prs/pr-003-phase2-math-A.md"   "### Stats"
assert_file_contains "$WS/prs/pr-004-phase2-coding-B.md" "### Stats"

# Merge both
approve_and_merge "$WS/prs/pr-003-phase2-math-A.md"   task/phase2/math/proof-A  phase/2
approve_and_merge "$WS/prs/pr-004-phase2-coding-B.md" task/phase2/coding/impl-B phase/2

assert_branch_absent "$WS" "task/phase2/math/proof-A"
assert_branch_absent "$WS" "task/phase2/coding/impl-B"
assert_branch_exists "$WS" "archive/tasks/phase2-math-A"
assert_branch_exists "$WS" "archive/tasks/phase2-coding-B"
assert_not_exists "$WS/tasks/phase2-math-A"
assert_not_exists "$WS/tasks/phase2-coding-B"
assert_git_log_contains "$WS" "proof A" "phase/2"
assert_git_log_contains "$WS" "impl B"  "phase/2"

# close_phase.sh should succeed — all tasks merged
"$SCRIPT_DIR/close_phase.sh" phase/2 2>/dev/null
assert_branch_absent "$WS" "phase/2"
assert_tag_exists    "$WS" "phase2-complete"
assert_git_log_contains "$WS" "Phase 2 complete"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 3 — Stale PR detection
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 3: Stale PR detection ──"
echo ""

git -C "$WS" branch phase/3

# Create a task and backdate its PR created: timestamp to 5 days ago
"$SCRIPT_DIR/create_task_branch.sh" task/phase3/math/stale-test stale-task phase/3 2>/dev/null

OLD_TIMESTAMP=$(python3 -c "
from datetime import datetime, timezone, timedelta
print((datetime.now(timezone.utc) - timedelta(days=5)).strftime('%Y-%m-%dT%H:%M:%SZ'))
")
PR_STALE="$WS/prs/pr-005-stale-task.md"
sed -i.bak "s/^created: .*/created: ${OLD_TIMESTAMP}/" "$PR_STALE" && rm -f "${PR_STALE}.bak"

# Create a second (fresh) task — its PR created timestamp is right now
"$SCRIPT_DIR/create_task_branch.sh" task/phase3/math/fresh-test fresh-task phase/3 2>/dev/null

cd "$WS"
"$SCRIPT_DIR/check_stale_prs.sh" --days 2 2>/dev/null

assert_file_exists   "$WS/communications/stale-pr-warning.md"
assert_file_contains "$WS/communications/stale-pr-warning.md" "stale-task"
assert_file_not_contains "$WS/communications/stale-pr-warning.md" "fresh-task"

# With threshold 10 days: neither PR is stale
rm -f "$WS/communications/stale-pr-warning.md"
"$SCRIPT_DIR/check_stale_prs.sh" --days 10 2>/dev/null
assert_file_absent "$WS/communications/stale-pr-warning.md"

# Clean up: merge both tasks, close phase/3
commit_in_worktree "$WS/tasks/stale-task" "math_agents/comms/stale.md" "# stale work" "[math-lead] math: stale task done"
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase3/math/stale-test 2>/dev/null
approve_and_merge "$PR_STALE" task/phase3/math/stale-test phase/3

commit_in_worktree "$WS/tasks/fresh-task" "math_agents/comms/fresh.md" "# fresh work" "[math-lead] math: fresh task done"
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase3/math/fresh-test 2>/dev/null
approve_and_merge "$WS/prs/pr-006-fresh-task.md" task/phase3/math/fresh-test phase/3

"$SCRIPT_DIR/close_phase.sh" phase/3 2>/dev/null
assert_tag_exists "$WS" "phase3-complete"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 4 — Conflict detection in open_pr.sh
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 4: Conflict detection ──"
echo ""

git -C "$WS" checkout phase3-complete 2>/dev/null
git -C "$WS" branch phase/4 2>/dev/null
git -C "$WS" checkout main 2>/dev/null

# Add a shared file to phase/4 (common ancestor for both tasks)
git -C "$WS" checkout phase/4 2>/dev/null
echo "original content" > "$WS/math_agents/comms/shared.md"
git -C "$WS" add -A 2>/dev/null
git -C "$WS" commit -m "[test] init: add shared file to phase/4" 2>/dev/null
git -C "$WS" checkout main 2>/dev/null

# Task A: modifies shared.md → "version A"
"$SCRIPT_DIR/create_task_branch.sh" task/phase4/math/version-A conflict-A phase/4 2>/dev/null
commit_in_worktree \
    "$WS/tasks/conflict-A" \
    "math_agents/comms/shared.md" \
    "version A" \
    "[math-lead] math: version A of shared file"

# Merge task A into phase/4 (phase/4 now has "version A")
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase4/math/version-A 2>/dev/null
approve_and_merge "$WS/prs/pr-007-conflict-A.md" task/phase4/math/version-A phase/4

# Task B: starts from one commit BEFORE task A was merged (the "add shared file" commit).
# Modifies shared.md → "version B". This creates a true 3-way conflict vs phase/4.
ANCESTOR_COMMIT=$(git -C "$WS" rev-parse "phase/4^")
git -C "$WS" branch task/phase4/math/version-B "$ANCESTOR_COMMIT"
git -C "$WS" worktree add "$WS/tasks/conflict-B" task/phase4/math/version-B

commit_in_worktree \
    "$WS/tasks/conflict-B" \
    "math_agents/comms/shared.md" \
    "version B — conflicts with A" \
    "[math-lead] math: version B of shared file"

# Manually create a minimal PR stub for task B (since create_task_branch.sh wasn't used)
cat > "$WS/prs/pr-008-conflict-B.md" << 'EOF'
---
id: pr-008
branch: task/phase4/math/version-B
slug: conflict-B
phase-branch: phase/4
status: pending
created: 2026-01-01T00:00:00Z
merged: —
merge-commit: —
---

## Task description
Conflict detection test — task B modifies same file as task A.

## Diff
<!-- populated by open_pr.sh -->

## Review
<!-- reviewer: write verdict here -->
EOF

cd "$WS"

# open_pr.sh should detect the 3-way conflict and refuse
assert_exits_nonzero \
    "open_pr.sh detects 3-way conflict and rejects PR" \
    "$SCRIPT_DIR/open_pr.sh" "task/phase4/math/version-B"

# PR file should NOT have been populated with a diff (conflict aborted early)
assert_file_not_contains "$WS/prs/pr-008-conflict-B.md" "### Stats"

# Clean up: remove conflict-B worktree + branch + PR file; then close phase/4
git -C "$WS" worktree remove "$WS/tasks/conflict-B" --force 2>/dev/null || true
git -C "$WS" branch -D task/phase4/math/version-B 2>/dev/null || true
rm -f "$WS/prs/pr-008-conflict-B.md"

"$SCRIPT_DIR/close_phase.sh" phase/4 2>/dev/null
assert_tag_exists "$WS" "phase4-complete"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 5 — Full git log shape and archive integrity
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 5: Git log shape and archive integrity ──"
echo ""

# main should have phase boundary commits and tags from all four phases
assert_git_log_contains "$WS" "Phase 0 complete"
assert_git_log_contains "$WS" "Phase 2 complete"
assert_git_log_contains "$WS" "Phase 3 complete"
assert_git_log_contains "$WS" "Phase 4 complete"

assert_tag_exists "$WS" "phase2-complete"
assert_tag_exists "$WS" "phase3-complete"
assert_tag_exists "$WS" "phase4-complete"

# All task worktrees should be removed
assert_not_exists "$WS/tasks/guard-task"
assert_not_exists "$WS/tasks/dup-slug"
assert_not_exists "$WS/tasks/phase2-math-A"
assert_not_exists "$WS/tasks/phase2-coding-B"
assert_not_exists "$WS/tasks/stale-task"
assert_not_exists "$WS/tasks/fresh-task"
assert_not_exists "$WS/tasks/conflict-A"

# Archive branches should be present
assert_branch_exists "$WS" "archive/tasks/guard-task"
assert_branch_exists "$WS" "archive/tasks/dup-slug"
assert_branch_exists "$WS" "archive/tasks/phase2-math-A"
assert_branch_exists "$WS" "archive/tasks/phase2-coding-B"

# PR files for merged tasks should reflect merged status
assert_file_contains "$WS/prs/pr-001-guard-task.md"       "status: merged"
assert_file_contains "$WS/prs/pr-003-phase2-math-A.md"    "status: merged"
assert_file_contains "$WS/prs/pr-004-phase2-coding-B.md"  "status: merged"

# Archive the project and verify history travels with it
cd "$PROJECT_ROOT"
"$SCRIPT_DIR/archive_project.sh" "$TEST_PROJECT_NAME" 2>/dev/null

ARCH="$PROJECT_ROOT/workspace/archive/$TEST_PROJECT_NAME"
assert_dir_exists "$ARCH/.git"
assert_git_log_contains "$ARCH" "Phase 0 complete"
assert_git_log_contains "$ARCH" "Phase 4 complete"

echo ""
