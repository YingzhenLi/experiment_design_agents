#!/bin/bash
# Merge an approved subtask branch into its parent task branch (--no-ff).
# Usage: merge_subtask.sh <subtask-branch> <task-branch>
# Example: merge_subtask.sh subtask/phase1-math-proof/math-gpt task/phase1/math/convergence-proof
# Called by: math-proof-checker or the approving reviewer agent

set -e

SUBTASK_BRANCH="$1"
TASK_BRANCH="$2"

if [ -z "$SUBTASK_BRANCH" ] || [ -z "$TASK_BRANCH" ]; then
    echo "Usage: merge_subtask.sh <subtask-branch> <task-branch>"
    echo "Example: merge_subtask.sh subtask/phase1-math-proof/math-gpt task/phase1/math/convergence-proof"
    exit 1
fi

# --- Resolve project root (works from worktrees) ---
_resolve_project_root() {
    local git_common
    git_common=$(git rev-parse --git-common-dir 2>/dev/null) || {
        echo "Error: not in a git repository" >&2
        exit 1
    }
    if [[ "$git_common" != /* ]]; then
        git_common="$(cd "$git_common" 2>/dev/null && pwd)"
    fi
    dirname "$git_common"
}

PROJECT_ROOT=$(_resolve_project_root)

# Verify both branches exist
if ! git show-ref --verify --quiet "refs/heads/$SUBTASK_BRANCH"; then
    echo "Error: subtask branch does not exist: $SUBTASK_BRANCH" >&2
    exit 1
fi
if ! git show-ref --verify --quiet "refs/heads/$TASK_BRANCH"; then
    echo "Error: task branch does not exist: $TASK_BRANCH" >&2
    exit 1
fi

# Find the task worktree (where TASK_BRANCH is checked out)
WORKTREE_PATH=$(git worktree list --porcelain | \
    awk -v b="refs/heads/$TASK_BRANCH" \
    '/^worktree /{wt=$2} /^branch / && $2==b{print wt; exit}')

if [ -z "$WORKTREE_PATH" ]; then
    echo "Error: no active worktree found for branch '$TASK_BRANCH'" >&2
    echo "Available worktrees:" >&2
    git worktree list >&2
    exit 1
fi

# Merge subtask into task branch (--no-ff preserves sub-agent commit history)
AGENT_NAME=$(basename "$SUBTASK_BRANCH")
git -C "$WORKTREE_PATH" merge --no-ff "$SUBTASK_BRANCH" \
    -m "[reviewer] merge: subtask ${SUBTASK_BRANCH} (${AGENT_NAME})"

# Remove subtask worktree if one exists (branch can't be deleted while checked out)
SUBTASK_WORKTREE=$(git worktree list --porcelain | \
    awk -v b="refs/heads/$SUBTASK_BRANCH" \
    '/^worktree /{wt=$2} /^branch / && $2==b{print wt; exit}')
if [ -n "$SUBTASK_WORKTREE" ]; then
    git worktree remove "$SUBTASK_WORKTREE" --force 2>/dev/null || true
fi

# Delete subtask branch
git branch -D "$SUBTASK_BRANCH"

echo ""
echo "Merged  : $SUBTASK_BRANCH → $TASK_BRANCH (--no-ff)"
echo "Worktree: $WORKTREE_PATH"
echo "Subtask branch deleted."
