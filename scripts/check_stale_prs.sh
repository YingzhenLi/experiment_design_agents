#!/bin/bash
# Scan prs/ for pending PRs older than a threshold and warn research-lead.
# Usage: check_stale_prs.sh [--days <N>]
# Default threshold: 2 days
# Called by: research-lead at session start and phase transitions

STALE_DAYS=2

while [[ $# -gt 0 ]]; do
    case "$1" in
        --days) STALE_DAYS="$2"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

if [ ! -d ".git" ]; then
    echo "Error: must be run from the project root (workspace/current/)" >&2
    exit 1
fi

if [ ! -d "prs" ] || [ -z "$(ls prs/pr-*.md 2>/dev/null)" ]; then
    echo "No PRs found. Nothing to check."
    exit 0
fi

NOW=$(date +%s)
STALE_FOUND=()

for PR_FILE in prs/pr-*.md; do
    [ -f "$PR_FILE" ] || continue

    STATUS=$(grep "^status:" "$PR_FILE" | sed 's/status: //')
    [ "$STATUS" = "pending" ] || continue

    CREATED=$(grep "^created:" "$PR_FILE" | sed 's/created: //')
    [ -z "$CREATED" ] && continue

    # Cross-platform ISO 8601 timestamp parsing
    CREATED_S=$(python3 -c "
import sys
from datetime import datetime, timezone
try:
    dt = datetime.fromisoformat('${CREATED}'.replace('Z', '+00:00'))
    print(int(dt.timestamp()))
except Exception:
    print(0)
" 2>/dev/null || echo 0)

    AGE_DAYS=$(( (NOW - CREATED_S) / 86400 ))

    if [ "$AGE_DAYS" -ge "$STALE_DAYS" ]; then
        BRANCH=$(grep "^branch:" "$PR_FILE" | sed 's/branch: //')
        PR_ID=$(grep "^id:" "$PR_FILE" | sed 's/id: //')
        STALE_FOUND+=("${PR_ID} — ${BRANCH} (${AGE_DAYS} days old) — ${PR_FILE}")
    fi
done

if [ "${#STALE_FOUND[@]}" -eq 0 ]; then
    echo "No stale PRs found (threshold: ${STALE_DAYS} days)."
    exit 0
fi

# Write warning to communications/
mkdir -p communications
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
WARNING_FILE="communications/stale-pr-warning.md"

cat > "$WARNING_FILE" << EOF
# Stale PR Warning

Generated: ${TIMESTAMP}
Threshold: ${STALE_DAYS} days

## Stale PRs (pending > ${STALE_DAYS} days)

EOF

for ENTRY in "${STALE_FOUND[@]}"; do
    echo "- $ENTRY" >> "$WARNING_FILE"
done

cat >> "$WARNING_FILE" << EOF

## Action required

research-lead: follow up with the relevant team-lead or reviewer for each
stale PR above. Either escalate, extend the deadline, or close the PR.
EOF

echo "WARNING: ${#STALE_FOUND[@]} stale PR(s) found (>${STALE_DAYS} days pending)."
echo "Details written to: $WARNING_FILE"
for ENTRY in "${STALE_FOUND[@]}"; do
    echo "  - $ENTRY"
done
