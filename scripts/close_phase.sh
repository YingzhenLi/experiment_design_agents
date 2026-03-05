#!/bin/bash
# Merge a phase branch into main, tag the milestone, delete the phase branch.
# Usage: close_phase.sh <phase-branch>
# Example: close_phase.sh phase/1
# Called by: research-lead, from workspace/current/

set -e

PHASE_BRANCH="$1"

if [ -z "$PHASE_BRANCH" ]; then
    echo "Usage: close_phase.sh <phase-branch>"
    echo "Example: close_phase.sh phase/1"
    exit 1
fi

if [ ! -d ".git" ]; then
    echo "Error: must be run from the project root (workspace/current/)" >&2
    exit 1
fi

if ! git show-ref --verify --quiet "refs/heads/$PHASE_BRANCH"; then
    echo "Error: phase branch does not exist: $PHASE_BRANCH" >&2
    exit 1
fi

# Check for open PRs targeting this phase branch
OPEN_PRS=()
if [ -d "prs" ]; then
    while IFS= read -r pr_file; do
        [ -f "$pr_file" ] || continue
        branch_val=$(grep "^phase-branch:" "$pr_file" | sed 's/phase-branch: //')
        status_val=$(grep "^status:" "$pr_file" | sed 's/status: //')
        if [ "$branch_val" = "$PHASE_BRANCH" ] && [ "$status_val" = "pending" ]; then
            OPEN_PRS+=("$pr_file")
        fi
    done < <(find prs -maxdepth 1 -name "pr-*.md")
fi

if [ "${#OPEN_PRS[@]}" -gt 0 ]; then
    echo "Error: ${#OPEN_PRS[@]} open PR(s) still targeting $PHASE_BRANCH:" >&2
    for f in "${OPEN_PRS[@]}"; do
        echo "  $f" >&2
    done
    echo "Merge or revert all task PRs before closing the phase." >&2
    exit 1
fi

# Extract phase number for the tag
PHASE_NUM=$(echo "$PHASE_BRANCH" | grep -oE '[0-9]+$')
TAG="phase${PHASE_NUM}-complete"

if git tag -l | grep -q "^${TAG}$"; then
    echo "Error: tag '$TAG' already exists." >&2
    exit 1
fi

# Merge phase branch into main (--no-ff keeps phase boundary visible in log)
CURRENT=$(git branch --show-current)
git checkout main
git merge --no-ff "$PHASE_BRANCH" -m "[research-lead] phase: Phase ${PHASE_NUM} complete"

# Tag the merge commit
git tag "$TAG"

# Delete phase branch
git branch -d "$PHASE_BRANCH"

# Return to previous branch if not main
if [ "$CURRENT" != "main" ] && git show-ref --verify --quiet "refs/heads/$CURRENT"; then
    git checkout "$CURRENT"
fi

echo ""
echo "Phase ${PHASE_NUM} closed."
echo "  Merged  : $PHASE_BRANCH → main"
echo "  Tag     : $TAG"
echo "  Deleted : $PHASE_BRANCH"
echo ""
echo "To start Phase $((PHASE_NUM + 1)), call begin_tracking.sh"
echo "or manually: git branch phase/$((PHASE_NUM + 1))"
