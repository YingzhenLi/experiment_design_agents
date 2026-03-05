#!/bin/bash
# Create a task branch + worktree and generate a PR stub.
# Usage: create_task_branch.sh <branch-name> <slug> <base-branch>
# Example: create_task_branch.sh task/phase1/math/convergence-proof phase1-math-proof phase/1
# Called by: research-lead, from workspace/current/

set -e

BRANCH="$1"
SLUG="$2"
BASE_BRANCH="$3"

if [ -z "$BRANCH" ] || [ -z "$SLUG" ] || [ -z "$BASE_BRANCH" ]; then
    echo "Usage: create_task_branch.sh <branch-name> <slug> <base-branch>"
    echo "Example: create_task_branch.sh task/phase1/math/convergence-proof phase1-math-proof phase/1"
    exit 1
fi

if [ ! -d ".git" ]; then
    echo "Error: must be run from the project root (workspace/current/)" >&2
    exit 1
fi

# Verify base branch exists
if ! git show-ref --verify --quiet "refs/heads/$BASE_BRANCH"; then
    echo "Error: base branch does not exist: $BASE_BRANCH" >&2
    echo "Did you call begin_tracking.sh first?" >&2
    exit 1
fi

# Check slug not already in use
if [ -d "tasks/$SLUG" ]; then
    echo "Error: worktree already exists at tasks/$SLUG" >&2
    exit 1
fi

# Create branch off base and add worktree
git branch "$BRANCH" "$BASE_BRANCH"
mkdir -p tasks
git worktree add "tasks/$SLUG" "$BRANCH"

# Determine next PR ID
PR_COUNT=$(find prs -maxdepth 1 -name "pr-*.md" 2>/dev/null | wc -l | tr -d ' ')
PR_NUM=$((PR_COUNT + 1))
PR_ID=$(printf "pr-%03d" "$PR_NUM")
PR_FILE="prs/${PR_ID}-${SLUG}.md"

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

cat > "$PR_FILE" << EOF
---
id: ${PR_ID}
branch: ${BRANCH}
slug: ${SLUG}
phase-branch: ${BASE_BRANCH}
status: pending
created: ${TIMESTAMP}
merged: —
merge-commit: —
---

## Task description

<!-- research-lead: fill in the task description and assignee below -->
<!-- assignee: <agent-name> -->
<!-- reviewer: <team-reviewer> -->

## Diff

<!-- populated by open_pr.sh -->

## Review

<!-- reviewer: write verdict here -->
<!-- Use: approved / changes-requested -->
<!-- Then append to: communications/${PR_ID}-log.md -->
EOF

echo "Task branch created : $BRANCH"
echo "Base               : $BASE_BRANCH"
echo "Worktree           : workspace/current/tasks/$SLUG/"
echo "PR stub            : $PR_FILE"
echo ""
echo "Next steps:"
echo "  1. Fill in task description in $PR_FILE"
echo "  2. Direct agents to work in: workspace/current/tasks/$SLUG/"
echo "  3. Agents call: snapshot.sh \"[<agent>] <scope>: <desc>\" from that directory"
echo "  4. When complete, agent calls: open_pr.sh $BRANCH"
