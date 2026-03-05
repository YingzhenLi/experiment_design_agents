#!/bin/bash
# Revert a previously merged task by its PR ID.
# Usage: revert_task.sh <pr-id>
# Example: revert_task.sh pr-001
# Called by: research-lead, from workspace/current/

set -e

PR_ID="$1"

if [ -z "$PR_ID" ]; then
    echo "Usage: revert_task.sh <pr-id>"
    echo "Example: revert_task.sh pr-001"
    exit 1
fi

if [ ! -d ".git" ]; then
    echo "Error: must be run from the project root (workspace/current/)" >&2
    exit 1
fi

# Find PR file
PR_FILE=$(find prs -maxdepth 1 -name "${PR_ID}-*.md" 2>/dev/null | head -1)
if [ -z "$PR_FILE" ]; then
    echo "Error: no PR file found for: $PR_ID" >&2
    echo "Available PRs:" >&2
    ls prs/pr-*.md 2>/dev/null | sed 's/^/  /' >&2
    exit 1
fi

# Verify it was merged
STATUS=$(grep "^status:" "$PR_FILE" | sed 's/status: //')
if [ "$STATUS" != "merged" ]; then
    echo "Error: PR status is '$STATUS'. Can only revert merged PRs." >&2
    exit 1
fi

# Get merge commit hash
MERGE_COMMIT=$(grep "^merge-commit:" "$PR_FILE" | sed 's/merge-commit: //')
if [ -z "$MERGE_COMMIT" ] || [ "$MERGE_COMMIT" = "—" ]; then
    echo "Error: no merge-commit recorded in $PR_FILE" >&2
    echo "Cannot revert without the commit hash." >&2
    exit 1
fi

# Verify commit exists
if ! git cat-file -e "${MERGE_COMMIT}^{commit}" 2>/dev/null; then
    echo "Error: commit '$MERGE_COMMIT' not found in git history." >&2
    exit 1
fi

SLUG=$(grep "^slug:" "$PR_FILE" | sed 's/slug: //')

# Revert the squash commit with a conventional message
git revert "$MERGE_COMMIT" --no-commit
git commit -m "[research-lead] revert: task ${PR_ID} (${SLUG})"

REVERT_COMMIT=$(git rev-parse HEAD)
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Update PR file status
sed -i.bak "s/^status: .*/status: reverted/" "$PR_FILE" && rm -f "${PR_FILE}.bak"

# Append to communications log
COMM_LOG="communications/${PR_ID}-log.md"
if [ -f "$COMM_LOG" ]; then
    cat >> "$COMM_LOG" << EOF

### ${TIMESTAMP} — Reverted
Task reverted by research-lead. Revert commit: ${REVERT_COMMIT}
EOF
fi

echo ""
echo "Reverted task : $PR_ID ($SLUG)"
echo "Revert commit : $REVERT_COMMIT"
echo "PR status     : reverted"
