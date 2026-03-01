#!/bin/bash
# Copy agents to platform directory
# Usage: ./scripts/setup_agents.sh [platform_dir]
# Example: ./scripts/setup_agents.sh .claude/agents

set -e

PLATFORM_DIR="${1:-.claude/agents}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "Copying agents to $PLATFORM_DIR for platform discovery..."
echo ""

# Create platform directory if it doesn't exist
mkdir -p "$PLATFORM_DIR"

# Get absolute path to agent directory
AGENT_DIR="$PROJECT_ROOT/system/agents"

# Validate all agents before copying
VALIDATE="$SCRIPT_DIR/validate_agent.sh"
VALIDATION_FAILED=0

echo "Validating agents..."
for agent in "$AGENT_DIR/research-lead.md" \
             "$AGENT_DIR"/math_agents/*.md \
             "$AGENT_DIR"/coding_agents/*.md \
             "$AGENT_DIR"/design_agents/*.md; do
    if ! "$VALIDATE" "$agent" > /dev/null 2>&1; then
        "$VALIDATE" "$agent"
        VALIDATION_FAILED=1
    fi
done

if [ "$VALIDATION_FAILED" -eq 1 ]; then
    echo ""
    echo "❌ Validation failed. Fix the violations above before deploying."
    exit 1
fi

echo "✅ All agents validated."
echo ""

# Copy research lead
cp "$AGENT_DIR/research-lead.md" "$PLATFORM_DIR/research-lead.md"
echo "✓ Copied research-lead.md"

# Copy math agents
cp "$AGENT_DIR/math_agents"/*.md "$PLATFORM_DIR/"
echo "✓ Copied math agents"

# Copy coding agents
cp "$AGENT_DIR/coding_agents"/*.md "$PLATFORM_DIR/"
echo "✓ Copied coding agents"

# Copy design agents
cp "$AGENT_DIR/design_agents"/*.md "$PLATFORM_DIR/"
echo "✓ Copied design agents"

# Count total agents
TOTAL=$(ls -1 "$PLATFORM_DIR"/*.md 2>/dev/null | wc -l)
echo ""
echo "✅ Successfully copied $TOTAL agents to $PLATFORM_DIR"
echo ""
echo "⚠️  Note: These are copies, not symlinks."
echo "   If you update system/agents/, run this script again to sync."
echo ""
echo "Platform-specific notes:"
echo "  Claude Code: Agents auto-discovered from .claude/agents/"
echo "  Gemini CLI: Enable with {\"experimental\":{\"enableAgents\":true}} in settings"
echo "  GPT Codex: Copy to .agents/skills/<agent-name>/SKILL.md instead"
echo ""
echo "Alternative: Use symlinks (auto-updates when system/agents/ changes):"
echo "  ./scripts/symlink_agents.sh $PLATFORM_DIR"
