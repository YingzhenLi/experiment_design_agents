#!/bin/bash
# Squash-merge an approved task branch into its phase branch.
# Usage: merge_task.sh <task-branch> <phase-branch>
# Example: merge_task.sh task/phase1/math/convergence-proof phase/1
# Called by: research-lead, from workspace/current/

set -e

TASK_BRANCH="$1"
PHASE_BRANCH="$2"

if [ -z "$TASK_BRANCH" ] || [ -z "$PHASE_BRANCH" ]; then
    echo "Usage: merge_task.sh <task-branch> <phase-branch>"
    echo "Example: merge_task.sh task/phase1/math/convergence-proof phase/1"
    exit 1
fi

if [ ! -d ".git" ]; then
    echo "Error: must be run from the project root (workspace/current/)" >&2
    exit 1
fi

# --- Find and validate PR file ---
PR_FILE=$(grep -rl "^branch: ${TASK_BRANCH}$" prs/ 2>/dev/null | head -1)
if [ -z "$PR_FILE" ]; then
    echo "Error: no PR file found for branch '$TASK_BRANCH'" >&2
    exit 1
fi

STATUS=$(grep "^status:" "$PR_FILE" | sed 's/status: //')
if [ "$STATUS" != "approved" ]; then
    echo "Error: PR status is '${STATUS}', not 'approved'. Cannot merge." >&2
    echo "Team-reviewer must write 'approved' in ${PR_FILE} first." >&2
    exit 1
fi

PR_ID=$(grep "^id:" "$PR_FILE" | sed 's/id: //')
SLUG=$(grep "^slug:" "$PR_FILE" | sed 's/slug: //')

# Derive team and task description for the squash commit message
TEAM=$(echo "$TASK_BRANCH" | sed 's|task/[^/]*/\([^/]*\)/.*|\1|')
TASK_DESC=$(echo "$TASK_BRANCH" | sed 's|task/[^/]*/[^/]*/||' | tr '-' ' ')

# --- Squash-merge into phase branch ---
PREVIOUS_BRANCH=$(git branch --show-current)
git checkout "$PHASE_BRANCH"

# Attempt merge; on conflict retry up to 2 times with ours strategy on known safe files
MERGE_ATTEMPT=0
MERGE_SUCCESS=0

while [ $MERGE_ATTEMPT -lt 2 ] && [ $MERGE_SUCCESS -eq 0 ]; do
    MERGE_ATTEMPT=$((MERGE_ATTEMPT + 1))
    if git merge --squash "$TASK_BRANCH" 2>/dev/null; then
        MERGE_SUCCESS=1
    else
        if [ $MERGE_ATTEMPT -lt 2 ]; then
            echo "Merge attempt $MERGE_ATTEMPT failed. Trying to auto-resolve..."
            # Accept phase branch version for project_status.md (owned by research-lead)
            git checkout HEAD -- project_status.md 2>/dev/null || true
            git add -A
        fi
    fi
done

if [ $MERGE_SUCCESS -eq 0 ]; then
    git merge --abort 2>/dev/null || true
    git checkout "$PREVIOUS_BRANCH" 2>/dev/null || true
    echo "" >&2
    echo "ERROR: Could not auto-resolve merge conflicts after 2 attempts." >&2
    echo "Please resolve manually:" >&2
    echo "  1. cd workspace/current/" >&2
    echo "  2. git checkout $PHASE_BRANCH" >&2
    echo "  3. git merge --squash $TASK_BRANCH" >&2
    echo "  4. Resolve conflicts, then: git commit" >&2
    echo "  5. Then run merge_task.sh again or complete manually." >&2
    exit 1
fi

git commit -m "[research-lead] ${TEAM}: ${TASK_DESC}"
MERGE_COMMIT=$(git rev-parse HEAD)

# --- Remove worktree first (branch can't be deleted while checked out) ---
if [ -d "tasks/$SLUG" ]; then
    git worktree remove "tasks/$SLUG" --force 2>/dev/null || rm -rf "tasks/$SLUG"
fi
git worktree prune 2>/dev/null || true

# --- Archive task branch (preserve full history) ---
ARCHIVE_BRANCH="archive/tasks/${SLUG}"
git branch "$ARCHIVE_BRANCH" "$TASK_BRANCH"
git branch -D "$TASK_BRANCH"

# --- Update PR file ---
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
sed -i.bak \
    -e "s/^status: .*/status: merged/" \
    -e "s/^merged: .*/merged: ${TIMESTAMP}/" \
    -e "s/^merge-commit: .*/merge-commit: ${MERGE_COMMIT}/" \
    "$PR_FILE" && rm -f "${PR_FILE}.bak"

# --- Update communications log ---
COMM_LOG="communications/${PR_ID}-log.md"
if [ -f "$COMM_LOG" ]; then
    cat >> "$COMM_LOG" << EOF

### ${TIMESTAMP} — Merged
Squash-merged into ${PHASE_BRANCH}. Commit: ${MERGE_COMMIT}
Task branch archived as: ${ARCHIVE_BRANCH}
EOF
fi

# Return to previous branch
git checkout "$PREVIOUS_BRANCH" 2>/dev/null || git checkout main

echo ""
echo "Merged  : $TASK_BRANCH → $PHASE_BRANCH"
echo "Commit  : $MERGE_COMMIT"
echo "Archived: $ARCHIVE_BRANCH"
echo "PR      : $PR_FILE (status: merged)"
