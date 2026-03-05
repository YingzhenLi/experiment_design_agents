#!/bin/bash
# Commit all current changes on the active branch.
# Usage: snapshot.sh "<message>"
# Message format: [<agent>] <scope>: <description>
# Example: snapshot.sh "[math-lead] math: completed convergence proof"
# Called by: team-leads (math-lead, code-lead, design-lead)

set -e

MSG="$1"

if [ -z "$MSG" ]; then
    echo "Usage: snapshot.sh \"[<agent>] <scope>: <description>\""
    echo "Example: snapshot.sh \"[math-lead] math: completed convergence proof\""
    exit 1
fi

# Enforce conventional commit format: [<agent>] <scope>: <description>
if ! echo "$MSG" | grep -qE '^\[.+\] [^:]+: .+'; then
    echo "Error: message must follow format: [<agent>] <scope>: <description>"
    echo "  Good: [math-lead] math: derived convergence bound"
    echo "  Good: [code-lead] code: implemented training loop"
    echo "  Bad:  completed proof"
    exit 1
fi

# Nothing to commit — exit cleanly
if git diff --quiet && git diff --staged --quiet && \
   [ -z "$(git ls-files --others --exclude-standard)" ]; then
    echo "Nothing to commit on branch '$(git branch --show-current)'. Skipping."
    exit 0
fi

git add -A
git commit -m "$MSG"

echo "Committed on '$(git branch --show-current)': $MSG"
