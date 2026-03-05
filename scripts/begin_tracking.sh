#!/bin/bash
# Commit all Phase 0 outputs and create the first phase branch.
# Usage: begin_tracking.sh
# Called by: research-lead, from workspace/current/

set -e

if [ ! -d ".git" ]; then
    echo "Error: must be run from the project root (workspace/current/)" >&2
    exit 1
fi

# Stage all project files (gitignore excludes tasks/, prs/, binaries etc.)
git add -A

if git diff --staged --quiet; then
    echo "No Phase 0 files to commit (nothing staged)."
else
    git commit -m "[research-lead] init: Phase 0 complete"
    echo "Phase 0 outputs committed on main."
fi

# Create phase/1 branch pointing to current main HEAD
if git show-ref --verify --quiet refs/heads/phase/1; then
    echo "Branch 'phase/1' already exists — skipping creation."
else
    git branch phase/1
    echo "Branch created: phase/1"
fi

echo ""
echo "Git tracking is now active."
echo "All task branches for Phase 1 should target: phase/1"
echo ""
echo "When assigning a task, call:"
echo "  create_task_branch.sh <branch-name> <slug> phase/1"
