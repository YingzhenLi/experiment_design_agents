#!/bin/bash
# Symlink agents for platform discovery
# Usage: ./scripts/symlink_agents.sh [platform_dir]
# Example: ./scripts/symlink_agents.sh .claude/agents

set -e

PLATFORM_DIR="${1:-.claude/agents}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "Creating symlinks in $PLATFORM_DIR for agent discovery..."

# Create platform directory if it doesn't exist
mkdir -p "$PLATFORM_DIR"

# Get absolute path to agent directory
AGENT_DIR="$PROJECT_ROOT/system/agents"

# Validate all agents before symlinking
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

# Symlink research lead
ln -sf "$AGENT_DIR/research-lead.md" "$PLATFORM_DIR/research-lead.md"
echo "✓ Linked research-lead.md"

# Symlink math agents
for agent in "$AGENT_DIR/math_agents"/*.md; do
    filename=$(basename "$agent")
    ln -sf "$agent" "$PLATFORM_DIR/$filename"
    echo "✓ Linked $filename"
done

# Symlink coding agents
for agent in "$AGENT_DIR/coding_agents"/*.md; do
    filename=$(basename "$agent")
    ln -sf "$agent" "$PLATFORM_DIR/$filename"
    echo "✓ Linked $filename"
done

# Symlink design agents
for agent in "$AGENT_DIR/design_agents"/*.md; do
    filename=$(basename "$agent")
    ln -sf "$agent" "$PLATFORM_DIR/$filename"
    echo "✓ Linked $filename"
done

# Count total agents
TOTAL=$(ls -1 "$PLATFORM_DIR"/*.md 2>/dev/null | wc -l)
echo ""
echo "✅ Successfully linked $TOTAL agents to $PLATFORM_DIR"
echo ""
echo "Platform-specific notes:"
echo "  Claude Code: Agents auto-discovered from .claude/agents/"
echo "  Gemini CLI: Enable with {\"experimental\":{\"enableAgents\":true}} in settings"
echo "  GPT Codex: Copy to .agents/skills/<agent-name>/SKILL.md instead"
