#!/bin/bash
# Edge-case and regression tests for the git tracking system.
# Covers: snapshot.sh format enforcement and idempotency, open_pr.sh re-open
# cycle, multiple subtasks on one task, merge-commit hash recording,
# begin_tracking.sh idempotency, push_project.sh no-remote, and a full
# 3-phase sequential lifecycle with content verification.
# Always cleans up on exit (pass or fail).
# Usage: ./scripts/test_git_tracking_edge_cases.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TEST_PROJECT_NAME="test_edge_$$"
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

assert_git_log_absent() {
    local dir="$1" pattern="$2" ref="${3:-HEAD}"
    ! git -C "$dir" log "$ref" --oneline 2>/dev/null | grep -q "$pattern" \
        && ok "git log ($ref) absent: $pattern" \
        || fail "git log ($ref) should NOT contain: $pattern"
}

assert_commit_count_ge() {
    # assert that git log has at least N commits matching pattern
    local dir="$1" pattern="$2" min="$3" ref="${4:-HEAD}"
    local count
    count=$(git -C "$dir" log "$ref" --oneline 2>/dev/null | grep -c "$pattern" || true)
    [ "$count" -ge "$min" ] \
        && ok "git log ($ref) has >= $min commits matching '$pattern' (found $count)" \
        || fail "git log ($ref) expected >= $min commits matching '$pattern', found $count"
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

assert_sha_like() {
    # Assert string looks like a git SHA (40 hex chars) or short SHA (7+)
    local label="$1" value="$2"
    echo "$value" | grep -qE '^[0-9a-f]{7,40}$' \
        && ok "$label is a git SHA: $value" \
        || fail "$label is not a git SHA: '$value'"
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
echo " Git Tracking Edge Case Tests"
echo "=============================================="
echo ""

# Bootstrap: new project + phase 0
"$SCRIPT_DIR/new_project.sh" "$TEST_PROJECT_NAME" 2>/dev/null
echo "# Phase 0 brief" > "$WS/user_brief.md"
echo "phase: 0" > "$WS/project_status.md"
"$SCRIPT_DIR/begin_tracking.sh" 2>/dev/null

# ══════════════════════════════════════════════════════════════════════════════
# PART 1 — snapshot.sh: format enforcement and idempotency
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 1: snapshot.sh format enforcement and idempotency ──"
echo ""

# Create task branch to work in
"$SCRIPT_DIR/create_task_branch.sh" task/phase1/math/snap-test snap-test phase/1 2>/dev/null
SNAP_WT="$WS/tasks/snap-test"

# --- Invalid format: no brackets ---
assert_exits_nonzero \
    "snapshot.sh rejects message with no [agent] brackets" \
    bash -c "cd '$SNAP_WT' && '$SCRIPT_DIR/snapshot.sh' 'math: missing brackets'"

# --- Invalid format: no scope ---
assert_exits_nonzero \
    "snapshot.sh rejects message with no scope" \
    bash -c "cd '$SNAP_WT' && '$SCRIPT_DIR/snapshot.sh' '[math-lead] did some work'"

# --- Invalid format: no colon separator ---
assert_exits_nonzero \
    "snapshot.sh rejects message with no colon" \
    bash -c "cd '$SNAP_WT' && '$SCRIPT_DIR/snapshot.sh' '[math-lead] math did some work'"

# --- Invalid format: empty description after colon ---
assert_exits_nonzero \
    "snapshot.sh rejects message with empty description" \
    bash -c "cd '$SNAP_WT' && '$SCRIPT_DIR/snapshot.sh' '[math-lead] math: '"

# --- Valid format accepted ---
echo "valid content" > "$SNAP_WT/math_agents/comms/snap-test.md"
assert_exits_zero \
    "snapshot.sh accepts valid format" \
    bash -c "cd '$SNAP_WT' && '$SCRIPT_DIR/snapshot.sh' '[math-lead] math: valid commit message'"

# --- Idempotency: calling again with nothing new should exit 0, no new commit ---
COMMIT_BEFORE=$(git -C "$SNAP_WT" rev-parse HEAD 2>/dev/null)
assert_exits_zero \
    "snapshot.sh exits 0 when nothing to commit" \
    bash -c "cd '$SNAP_WT' && '$SCRIPT_DIR/snapshot.sh' '[math-lead] math: no-op'"
COMMIT_AFTER=$(git -C "$SNAP_WT" rev-parse HEAD 2>/dev/null)
[ "$COMMIT_BEFORE" = "$COMMIT_AFTER" ] \
    && ok "no new commit created when nothing to commit" \
    || fail "HEAD moved unexpectedly: $COMMIT_BEFORE → $COMMIT_AFTER"

# --- Calling snapshot.sh again after a real change creates exactly one new commit ---
echo "more content" > "$SNAP_WT/math_agents/comms/snap-test2.md"
(cd "$SNAP_WT" && "$SCRIPT_DIR/snapshot.sh" "[math-lead] math: second real commit" 2>/dev/null)
COMMIT_AFTER2=$(git -C "$SNAP_WT" rev-parse HEAD 2>/dev/null)
[ "$COMMIT_BEFORE" != "$COMMIT_AFTER2" ] \
    && ok "new commit created after real change" \
    || fail "HEAD did not move after real file change"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 2 — begin_tracking.sh idempotency
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 2: begin_tracking.sh idempotency ──"
echo ""

# Record state before second call
COMMITS_BEFORE=$(git -C "$WS" log --oneline 2>/dev/null | wc -l | tr -d ' ')
BRANCHES_BEFORE=$(git -C "$WS" branch 2>/dev/null | wc -l | tr -d ' ')

# Call begin_tracking.sh a second time — should not error, not create duplicate commit/branch
assert_exits_zero \
    "begin_tracking.sh exits 0 on second call" \
    "$SCRIPT_DIR/begin_tracking.sh"

COMMITS_AFTER=$(git -C "$WS" log --oneline 2>/dev/null | wc -l | tr -d ' ')
# No extra commit should have been created
[ "$COMMITS_BEFORE" -eq "$COMMITS_AFTER" ] \
    && ok "begin_tracking.sh: no duplicate commit on second call" \
    || fail "begin_tracking.sh: commit count changed: $COMMITS_BEFORE → $COMMITS_AFTER"

# phase/1 branch still exists (not duplicated / not destroyed)
assert_branch_exists "$WS" "phase/1"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 3 — open_pr.sh re-open cycle (changes-requested → re-open)
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 3: open_pr.sh re-open cycle ──"
echo ""

# Use the snap-test task already created in Part 1; open its PR
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase1/math/snap-test 2>/dev/null
PR_FILE="$WS/prs/pr-001-snap-test.md"
COMM_LOG="$WS/communications/pr-001-log.md"

assert_file_contains "$PR_FILE" "status: pending"
assert_file_contains "$PR_FILE" "### Stats"
assert_file_contains "$COMM_LOG" "PR opened"

# Reviewer requests changes
sed -i.bak "s/^status: .*/status: changes-requested/" "$PR_FILE" && rm -f "${PR_FILE}.bak"
assert_file_contains "$PR_FILE" "status: changes-requested"

# Agent makes another change and re-opens the PR
echo "revised content" > "$SNAP_WT/math_agents/comms/snap-revision.md"
(cd "$SNAP_WT" && "$SCRIPT_DIR/snapshot.sh" "[math-lead] math: revised after review" 2>/dev/null)
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase1/math/snap-test 2>/dev/null

# Status must be reset to pending by open_pr.sh
assert_file_contains "$PR_FILE" "status: pending"

# Diff should reflect the latest revision
assert_file_contains "$PR_FILE" "snap-revision"

# Communications log should have two PR-opened entries
OPEN_COUNT=$(grep -c "PR opened" "$COMM_LOG" 2>/dev/null || true)
[ "$OPEN_COUNT" -ge 2 ] \
    && ok "comms log has $OPEN_COUNT 'PR opened' entries (>= 2)" \
    || fail "comms log should have >= 2 'PR opened' entries, found $OPEN_COUNT"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 4 — merge_task.sh records merge-commit SHA in PR file
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 4: merge-commit SHA recorded in PR file ──"
echo ""

# Approve and merge the snap-test PR
sed -i.bak "s/^status: .*/status: approved/" "$PR_FILE" && rm -f "${PR_FILE}.bak"
cd "$WS"
"$SCRIPT_DIR/merge_task.sh" task/phase1/math/snap-test phase/1 2>/dev/null

assert_file_contains "$PR_FILE" "status: merged"

# merge-commit: field must have been populated with a real SHA
MERGE_COMMIT=$(grep "^merge-commit:" "$PR_FILE" | sed 's/merge-commit: //' | tr -d '[:space:]')
[ "$MERGE_COMMIT" != "—" ] && [ -n "$MERGE_COMMIT" ] \
    && ok "merge-commit field is not placeholder '—'" \
    || fail "merge-commit field still shows placeholder '—'"
assert_sha_like "merge-commit field" "$MERGE_COMMIT"

# The stored SHA must exist in phase/1's git history
git -C "$WS" cat-file -e "${MERGE_COMMIT}^{commit}" 2>/dev/null \
    && ok "merge-commit SHA exists in git history" \
    || fail "merge-commit SHA not found in git history: $MERGE_COMMIT"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 5 — Multiple subtasks merged into one task branch
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 5: Multiple subtasks on one task branch ──"
echo ""

# Create task for phase/1
"$SCRIPT_DIR/create_task_branch.sh" task/phase1/math/multi-sub multi-sub phase/1 2>/dev/null
MULTI_WT="$WS/tasks/multi-sub"

# Commit something on the task branch itself first (creates a base commit)
commit_in_worktree "$MULTI_WT" "math_agents/comms/multi-base.md" \
    "task base" "[math-lead] math: multi-sub task base"

# Subtask 1: math-specialist-A
git -C "$WS" branch subtask/multi-sub/specialist-A task/phase1/math/multi-sub 2>/dev/null
git -C "$WS" worktree add "$WS/tasks/subtask-A" subtask/multi-sub/specialist-A 2>/dev/null
commit_in_worktree "$WS/tasks/subtask-A" "math_agents/comms/subtask-A-output.md" \
    "specialist A result" "[math-specialist-A] math: derived lemma 1"

# Merge subtask A into task
"$SCRIPT_DIR/merge_subtask.sh" subtask/multi-sub/specialist-A task/phase1/math/multi-sub 2>/dev/null

# Subtask 2: math-specialist-B
git -C "$WS" branch subtask/multi-sub/specialist-B task/phase1/math/multi-sub 2>/dev/null
git -C "$WS" worktree add "$WS/tasks/subtask-B" subtask/multi-sub/specialist-B 2>/dev/null
commit_in_worktree "$WS/tasks/subtask-B" "math_agents/comms/subtask-B-output.md" \
    "specialist B result" "[math-specialist-B] math: proved theorem 2"

# Merge subtask B into task
"$SCRIPT_DIR/merge_subtask.sh" subtask/multi-sub/specialist-B task/phase1/math/multi-sub 2>/dev/null

# Both subtask branches must be deleted
assert_branch_absent "$WS" "subtask/multi-sub/specialist-A"
assert_branch_absent "$WS" "subtask/multi-sub/specialist-B"

# Both subtask worktrees must be removed
assert_not_exists "$WS/tasks/subtask-A"
assert_not_exists "$WS/tasks/subtask-B"

# Both subtask commits must appear in the task branch log
assert_git_log_contains "$WS/tasks/multi-sub" "lemma 1" "task/phase1/math/multi-sub"
assert_git_log_contains "$WS/tasks/multi-sub" "theorem 2" "task/phase1/math/multi-sub"

# Merge-commits for subtasks should be --no-ff (i.e. merge commits exist)
MERGE_COMMITS=$(git -C "$WS" log task/phase1/math/multi-sub --oneline --merges 2>/dev/null | wc -l | tr -d ' ')
[ "$MERGE_COMMITS" -ge 2 ] \
    && ok "task branch has >= 2 no-ff merge commits for subtasks (found $MERGE_COMMITS)" \
    || fail "expected >= 2 no-ff merge commits on task branch, found $MERGE_COMMITS"

# Approve + merge multi-sub into phase/1
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase1/math/multi-sub 2>/dev/null
MULTI_PR="$WS/prs/pr-002-multi-sub.md"
approve_and_merge "$MULTI_PR" task/phase1/math/multi-sub phase/1

assert_file_contains "$MULTI_PR" "status: merged"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 6 — push_project.sh fails gracefully without remote
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 6: push_project.sh fails gracefully without remote ──"
echo ""

# The test project has no remote configured — push should exit non-zero
assert_exits_nonzero \
    "push_project.sh exits non-zero when no remote configured" \
    bash -c "cd '$WS' && '$SCRIPT_DIR/push_project.sh'"

# The error output should mention 'origin' or 'remote' (informative, not cryptic)
OUTPUT=$(bash -c "cd '$WS' && '$SCRIPT_DIR/push_project.sh'" 2>&1 || true)
echo "$OUTPUT" | grep -qi "remote\|origin" \
    && ok "push_project.sh error mentions 'remote' or 'origin'" \
    || fail "push_project.sh error message not informative: '$OUTPUT'"

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# PART 7 — Full 3-phase sequential lifecycle with content verification
# ══════════════════════════════════════════════════════════════════════════════
echo "── Part 7: 3-phase sequential lifecycle ──"
echo ""

# Close phase/1 (snap-test and multi-sub both merged in Part 4/5)
"$SCRIPT_DIR/close_phase.sh" phase/1 2>/dev/null
assert_tag_exists "$WS" "phase1-complete"
assert_branch_absent "$WS" "phase/1"
assert_git_log_contains "$WS" "Phase 1 complete"

# ── Phase 2: two tasks (math + coding), each with distinct file content ──

git -C "$WS" branch phase/2 main 2>/dev/null
git -C "$WS" checkout phase/2 2>/dev/null
git -C "$WS" checkout main 2>/dev/null

"$SCRIPT_DIR/create_task_branch.sh" task/phase2/math/entropy-bound p2-entropy phase/2 2>/dev/null
"$SCRIPT_DIR/create_task_branch.sh" task/phase2/coding/eval-harness p2-harness phase/2 2>/dev/null

commit_in_worktree "$WS/tasks/p2-entropy" "math_agents/comms/entropy.md" \
    "entropy bound proof" "[math-lead] math: entropy bound derived"
commit_in_worktree "$WS/tasks/p2-harness" "coding_agents/comms/harness.md" \
    "eval harness code" "[code-lead] code: eval harness implemented"

# Open both PRs from workspace root
cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase2/math/entropy-bound 2>/dev/null
"$SCRIPT_DIR/open_pr.sh" task/phase2/coding/eval-harness 2>/dev/null

P2_ENTROPY_PR="$WS/prs/pr-003-p2-entropy.md"
P2_HARNESS_PR="$WS/prs/pr-004-p2-harness.md"

assert_file_contains "$P2_ENTROPY_PR" "entropy"
assert_file_contains "$P2_HARNESS_PR" "harness"

# Content from task branches must appear in diffs
assert_file_contains "$P2_ENTROPY_PR" "entropy bound proof"
assert_file_contains "$P2_HARNESS_PR" "eval harness code"

# Merge both
approve_and_merge "$P2_ENTROPY_PR" task/phase2/math/entropy-bound phase/2
approve_and_merge "$P2_HARNESS_PR" task/phase2/coding/eval-harness phase/2

# Both task branches archived
assert_branch_exists "$WS" "archive/tasks/p2-entropy"
assert_branch_exists "$WS" "archive/tasks/p2-harness"

# Content must be on phase/2
assert_git_log_contains "$WS" "entropy bound" "phase/2"
assert_git_log_contains "$WS" "eval harness" "phase/2"

# Close phase/2
"$SCRIPT_DIR/close_phase.sh" phase/2 2>/dev/null
assert_tag_exists "$WS" "phase2-complete"
assert_branch_absent "$WS" "phase/2"
assert_git_log_contains "$WS" "Phase 2 complete"

# ── Phase 3: one task with distinct content ──

git -C "$WS" branch phase/3 main 2>/dev/null
git -C "$WS" checkout phase/3 2>/dev/null
git -C "$WS" checkout main 2>/dev/null

"$SCRIPT_DIR/create_task_branch.sh" task/phase3/coding/deploy-script p3-deploy phase/3 2>/dev/null
commit_in_worktree "$WS/tasks/p3-deploy" "coding_agents/comms/deploy.md" \
    "deployment automation" "[code-lead] code: deploy script complete"

cd "$WS"
"$SCRIPT_DIR/open_pr.sh" task/phase3/coding/deploy-script 2>/dev/null
P3_DEPLOY_PR="$WS/prs/pr-005-p3-deploy.md"
assert_file_contains "$P3_DEPLOY_PR" "deployment automation"
approve_and_merge "$P3_DEPLOY_PR" task/phase3/coding/deploy-script phase/3

assert_git_log_contains "$WS" "deploy script" "phase/3"
"$SCRIPT_DIR/close_phase.sh" phase/3 2>/dev/null
assert_tag_exists "$WS" "phase3-complete"
assert_branch_absent "$WS" "phase/3"
assert_git_log_contains "$WS" "Phase 3 complete"

# ── Verify full git history on main ──

# All three phase-complete merges on main
assert_git_log_contains "$WS" "Phase 1 complete"
assert_git_log_contains "$WS" "Phase 2 complete"
assert_git_log_contains "$WS" "Phase 3 complete"

# All three tags on main
assert_tag_exists "$WS" "phase1-complete"
assert_tag_exists "$WS" "phase2-complete"
assert_tag_exists "$WS" "phase3-complete"

# Phase content reachable from main (squashed into phase branches, then no-ff to main)
assert_git_log_contains "$WS" "entropy bound"
assert_git_log_contains "$WS" "eval harness"
assert_git_log_contains "$WS" "deploy script"

# Verify tags point to actual commits (not dangling)
for TAG in phase1-complete phase2-complete phase3-complete; do
    SHA=$(git -C "$WS" rev-list -n1 "$TAG" 2>/dev/null)
    [ -n "$SHA" ] \
        && ok "tag $TAG points to commit $SHA" \
        || fail "tag $TAG is dangling or missing"
done

# No task worktrees remain
assert_not_exists "$WS/tasks/snap-test"
assert_not_exists "$WS/tasks/multi-sub"
assert_not_exists "$WS/tasks/p2-entropy"
assert_not_exists "$WS/tasks/p2-harness"
assert_not_exists "$WS/tasks/p3-deploy"

# No phase branches remain
assert_branch_absent "$WS" "phase/1"
assert_branch_absent "$WS" "phase/2"
assert_branch_absent "$WS" "phase/3"

echo ""

# ── cleanup and results are handled by the trap ──
