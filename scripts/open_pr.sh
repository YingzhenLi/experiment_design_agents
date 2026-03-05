#!/bin/bash
# Populate a PR file with the diff and open a GitHub PR if gh is available.
# Usage: open_pr.sh <branch-name>
# Called by: team-leads (math-lead, code-lead, design-lead)
# Can be called from the task worktree or from workspace/current/

set -e

BRANCH="$1"

if [ -z "$BRANCH" ]; then
    echo "Usage: open_pr.sh <branch-name>"
    echo "Example: open_pr.sh task/phase1/math/convergence-proof"
    exit 1
fi

# --- Resolve project root (works from worktrees too) ---
_resolve_project_root() {
    local git_common
    git_common=$(git rev-parse --git-common-dir 2>/dev/null) || {
        echo "Error: not in a git repository" >&2
        exit 1
    }
    # In a worktree, --git-common-dir returns absolute path to the common .git dir.
    # In main tree, it returns relative ".git".
    if [[ "$git_common" != /* ]]; then
        git_common="$(cd "$git_common" 2>/dev/null && pwd)"
    fi
    dirname "$git_common"
}

PROJECT_ROOT=$(_resolve_project_root)
cd "$PROJECT_ROOT"

# --- Find PR file ---
PR_FILE=$(grep -rl "^branch: ${BRANCH}$" prs/ 2>/dev/null | head -1)
if [ -z "$PR_FILE" ]; then
    echo "Error: no PR file found for branch '$BRANCH'" >&2
    echo "Did you create the branch with create_task_branch.sh?" >&2
    exit 1
fi

PHASE_BRANCH=$(grep "^phase-branch:" "$PR_FILE" | sed 's/phase-branch: //')
PR_ID=$(grep "^id:" "$PR_FILE" | sed 's/id: //')
SLUG=$(grep "^slug:" "$PR_FILE" | sed 's/slug: //')

# --- Pre-merge conflict detection ---
echo "Checking for conflicts: $BRANCH vs $PHASE_BRANCH ..."

# Use the 2-arg form of git merge-tree (git >= 2.38): exits with 1 on conflicts.
# The deprecated 3-arg form embeds conflict markers in diff format (+<<<<<<<)
# which makes ^<<<<<<< grep unreliable.
if ! git merge-tree "$PHASE_BRANCH" "$BRANCH" >/dev/null 2>&1; then
    echo ""
    echo "ERROR: Merge conflicts detected between '$BRANCH' and '$PHASE_BRANCH'." >&2
    echo "Please rebase your branch onto $PHASE_BRANCH and resolve conflicts" >&2
    echo "before opening a PR." >&2
    exit 1
fi
echo "No conflicts detected."

# --- Generate diff ---
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
DIFF_STAT=$(git diff "${PHASE_BRANCH}...${BRANCH}" --stat 2>/dev/null)
DIFF_FULL=$(git diff "${PHASE_BRANCH}...${BRANCH}" 2>/dev/null)

# --- Update PR file ---
# Reset status to pending (handles re-open after changes-requested)
sed -i.bak "s/^status: .*/status: pending/" "$PR_FILE" && rm -f "${PR_FILE}.bak"

# Rebuild file: keep head (above ## Diff) + new diff section + review section
PR_HEAD=$(awk '/^## Diff/{exit} {print}' "$PR_FILE")
PR_REVIEW=$(awk '/^## Review/{found=1} found{print}' "$PR_FILE")

{
    echo "$PR_HEAD"
    echo "## Diff"
    echo ""
    echo "Generated: $TIMESTAMP"
    echo ""
    echo "### Stats"
    echo '```'
    echo "$DIFF_STAT"
    echo '```'
    echo ""
    echo "### Full diff"
    echo '```diff'
    echo "$DIFF_FULL"
    echo '```'
    echo ""
    echo "$PR_REVIEW"
} > "${PR_FILE}.tmp" && mv "${PR_FILE}.tmp" "$PR_FILE"

echo "PR file updated: $PR_FILE"

# --- Append to communications log ---
mkdir -p communications
COMM_LOG="communications/${PR_ID}-log.md"

if [ ! -f "$COMM_LOG" ]; then
    cat > "$COMM_LOG" << EOF
# PR Log: ${PR_ID} (${SLUG})

branch: ${BRANCH}
phase-branch: ${PHASE_BRANCH}

## Events
EOF
fi

cat >> "$COMM_LOG" << EOF

### ${TIMESTAMP} — PR opened
Ready for review. See ${PR_FILE}.
Reviewer: check for \`approved\` or \`changes-requested\` verdict in that file,
then append your decision to this log.
EOF

echo "Communications log updated: $COMM_LOG"

# --- GitHub PR (optional, requires gh + remote) ---
if command -v gh &>/dev/null && git remote -v 2>/dev/null | grep -q origin; then
    echo "gh detected + remote configured. Creating GitHub PR..."
    # Push branch first
    git push origin "$BRANCH" 2>/dev/null || true
    PR_TITLE=$(echo "$SLUG" | tr '-' ' ' | sed 's/phase[0-9]* //' )
    gh pr create \
        --title "$PR_TITLE" \
        --body "See \`${PR_FILE}\` for diff and review notes." \
        --base "$PHASE_BRANCH" \
        --head "$BRANCH" \
        && echo "GitHub PR created." \
        || echo "Warning: gh pr create failed. Using local PR file only."
else
    echo "gh not available or no remote — using local PR file only."
fi

echo ""
echo "PR '${PR_ID}' is open. Awaiting review from team-reviewer."
echo "Reviewer: write verdict in '${PR_FILE}' then append to '${COMM_LOG}'."
