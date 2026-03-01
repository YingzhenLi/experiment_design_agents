#!/bin/bash
# Validate that an agent file conforms to Phase 13 structure
# Usage: ./scripts/validate_agent.sh <agent_file>
# Exit 0 = valid. Exit 1 = violations found.

AGENT_FILE="$1"

if [ -z "$AGENT_FILE" ]; then
    echo "Usage: ./scripts/validate_agent.sh <agent_file>"
    exit 1
fi

if [ ! -f "$AGENT_FILE" ]; then
    echo "ERROR: File not found: $AGENT_FILE"
    exit 1
fi

VIOLATIONS=0
AGENT_NAME=$(basename "$AGENT_FILE")

# Extract agent_type from YAML frontmatter
AGENT_TYPE=$(grep "^agent_type:" "$AGENT_FILE" | head -1 | sed 's/agent_type: *//')

# Skip files with no agent_type field (e.g. convention files, token files)
if [ -z "$AGENT_TYPE" ]; then
    echo "  SKIP [$AGENT_NAME] No agent_type: field — not an agent file"
    exit 0
fi

check() {
    local desc="$1"
    local pattern="$2"
    if ! grep -q "$pattern" "$AGENT_FILE"; then
        echo "  FAIL [$AGENT_NAME] Missing: $desc"
        VIOLATIONS=$((VIOLATIONS + 1))
    fi
}

echo "Validating: $AGENT_FILE (agent_type: $AGENT_TYPE)"

# Required for ALL agents
check "## Protocols section"                 "^## Protocols"
check "audit-log.md read instruction"        "audit-log\.md"
check "## Audit Log section"                 "^## Audit Log"
check "## Mandatory Behaviours or Checklist" "^## \(Mandatory Behaviours\|Checklist\)"

# Required for PI and team leads only
if [ "$AGENT_TYPE" = "pi" ] || [ "$AGENT_TYPE" = "team-lead" ]; then
    check "## User Dialogue section"             "^## User Dialogue"
    check "## Handoff Specification section"     "^## Handoff Specification"
    check "user-dialogue.md read instruction"    "user-dialogue\.md"
fi

# Convention file check: agents must read their team's convention file
if echo "$AGENT_FILE" | grep -q "math_agents"; then
    check "math-conventions.md read instruction"   "math-conventions\.md"
elif echo "$AGENT_FILE" | grep -q "coding_agents"; then
    check "code-conventions.md read instruction"   "code-conventions\.md"
elif echo "$AGENT_FILE" | grep -q "design_agents"; then
    check "design-conventions.md read instruction" "design-conventions\.md"
fi

if [ "$VIOLATIONS" -eq 0 ]; then
    echo "  OK [$AGENT_NAME] All checks passed"
    exit 0
else
    echo "  $VIOLATIONS violation(s) found in $AGENT_NAME"
    exit 1
fi
