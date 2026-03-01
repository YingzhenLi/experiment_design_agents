#!/bin/bash

# new_agent.sh - Create new agent from template
#
# Usage: ./scripts/new_agent.sh [type] [team] [name]
#
# Examples:
#   ./scripts/new_agent.sh specialist math pytorch-expert
#   ./scripts/new_agent.sh reviewer physics physics-team-reviewer
#   ./scripts/new_agent.sh team-lead physics physics-lead

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Template directory
TEMPLATE_DIR="$PROJECT_ROOT/system/templates"

# Agent directory
AGENT_DIR="$PROJECT_ROOT/system/agents"

# Function to print colored messages
print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Function to print usage
usage() {
    cat << EOF
Usage: $0 [type] [team] [name]

Create a new agent from template.

Arguments:
  type    Agent type: specialist, reviewer, or team-lead
  team    Team name (lowercase): math, coding, design, physics, etc.
  name    Agent name (kebab-case): pytorch-expert, physics-lead, etc.

Examples:
  $0 specialist math pytorch-expert
  $0 reviewer physics physics-team-reviewer
  $0 team-lead physics physics-lead

Templates available:
  - agent_template_specialist.md
  - agent_template_reviewer.md
  - agent_template_team_lead.md

For more information, see: system/docs/adding_new_agents.md
EOF
    exit 1
}

# Check arguments
if [ $# -ne 3 ]; then
    print_error "Wrong number of arguments"
    usage
fi

AGENT_TYPE="$1"
TEAM_NAME="$2"
AGENT_NAME="$3"

# Validate agent type
case "$AGENT_TYPE" in
    specialist)
        TEMPLATE_FILE="agent_template_specialist.md"
        ;;
    reviewer)
        TEMPLATE_FILE="agent_template_reviewer.md"
        ;;
    team-lead)
        TEMPLATE_FILE="agent_template_team_lead.md"
        ;;
    *)
        print_error "Invalid agent type: $AGENT_TYPE"
        echo "Must be: specialist, reviewer, or team-lead"
        usage
        ;;
esac

# Validate template exists
TEMPLATE_PATH="$TEMPLATE_DIR/$TEMPLATE_FILE"
if [ ! -f "$TEMPLATE_PATH" ]; then
    print_error "Template not found: $TEMPLATE_PATH"
    exit 1
fi

# Determine output path
TEAM_DIR="$AGENT_DIR/${TEAM_NAME}_agents"
OUTPUT_FILE="$TEAM_DIR/${AGENT_NAME//-/_}.md"  # Convert kebab-case to snake_case for filename

# Check if team directory exists, create if not
if [ ! -d "$TEAM_DIR" ]; then
    print_warning "Team directory doesn't exist: $TEAM_DIR"
    read -p "Create new team directory? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_error "Cancelled"
        exit 1
    fi
    mkdir -p "$TEAM_DIR"
    mkdir -p "$TEAM_DIR/comms"
    print_success "Created team directory: $TEAM_DIR"
fi

# Check if agent already exists
if [ -f "$OUTPUT_FILE" ]; then
    print_error "Agent already exists: $OUTPUT_FILE"
    read -p "Overwrite? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_error "Cancelled"
        exit 1
    fi
fi

# Get additional information from user
echo ""
print_info "Creating $AGENT_TYPE: $AGENT_NAME for $TEAM_NAME team"
echo ""

# Capitalize team name for display
TEAM_NAME_CAP="$(tr '[:lower:]' '[:upper:]' <<< ${TEAM_NAME:0:1})${TEAM_NAME:1}"

# Prompt for description
echo -n "Brief description (one line): "
read DESCRIPTION
if [ -z "$DESCRIPTION" ]; then
    DESCRIPTION="[Add description]"
fi

# Prompt for domain
echo -n "Domain area (e.g., mathematics, software, physics): "
read DOMAIN
if [ -z "$DOMAIN" ]; then
    DOMAIN="[domain]"
fi

# Prompt for convention file
DEFAULT_CONVENTION="${TEAM_NAME}_conventions.md"
echo -n "Convention file [$DEFAULT_CONVENTION]: "
read CONVENTION_FILE
if [ -z "$CONVENTION_FILE" ]; then
    CONVENTION_FILE="$DEFAULT_CONVENTION"
fi

# Prompt for tools
echo -n "Tools (comma-separated, default: Read, Write, Grep, Glob): "
read TOOLS
if [ -z "$TOOLS" ]; then
    TOOLS="Read, Write, Grep, Glob"
fi

# Prompt for model
echo -n "Model (inherit, gpt-5.2, gemini-3-flash, claude-opus-4-6, or custom): "
read MODEL
if [ -z "$MODEL" ]; then
    MODEL="inherit"
fi

# Prompt for output type
echo -n "What does this team produce? (e.g., proofs, code, simulations): "
read OUTPUTS
if [ -z "$OUTPUTS" ]; then
    OUTPUTS="outputs"
fi

echo ""
print_info "Creating agent file..."

# Copy template
cp "$TEMPLATE_PATH" "$OUTPUT_FILE"

# Perform replacements
# Note: Using | as sed delimiter to avoid issues with / in paths

# Basic placeholders
sed -i.bak "s|\[team-name\]|$TEAM_NAME|g" "$OUTPUT_FILE"
sed -i.bak "s|\[TEAM_NAME\]|$TEAM_NAME_CAP|g" "$OUTPUT_FILE"
sed -i.bak "s|\[team\]|$TEAM_NAME|g" "$OUTPUT_FILE"

# Agent-specific
if [ "$AGENT_TYPE" = "specialist" ]; then
    sed -i.bak "s|\[specialist-name\]|$AGENT_NAME|g" "$OUTPUT_FILE"
fi

sed -i.bak "s|\[agent-name\]|$AGENT_NAME|g" "$OUTPUT_FILE"
sed -i.bak "s|\[domain\]|$DOMAIN|g" "$OUTPUT_FILE"
sed -i.bak "s|\[CONVENTION_FILE\]|$CONVENTION_FILE|g" "$OUTPUT_FILE"
sed -i.bak "s|\[outputs\]|$OUTPUTS|g" "$OUTPUT_FILE"

# Update frontmatter
sed -i.bak "s|name: \[.*\]|name: ${TEAM_NAME}-${AGENT_NAME}|g" "$OUTPUT_FILE"
sed -i.bak "s|description: \[.*\]|description: $DESCRIPTION|g" "$OUTPUT_FILE"
sed -i.bak "s|tools: \[.*\]|tools: $TOOLS|g" "$OUTPUT_FILE"
sed -i.bak "s|model: \[.*\]|model: $MODEL|g" "$OUTPUT_FILE"

# Remove backup file
rm -f "${OUTPUT_FILE}.bak"

print_success "Agent file created: $OUTPUT_FILE"

# Check if convention file exists
CONVENTION_PATH="$TEAM_DIR/$CONVENTION_FILE"
if [ ! -f "$CONVENTION_PATH" ]; then
    print_warning "Convention file doesn't exist: $CONVENTION_PATH"
    read -p "Create convention file? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        cat > "$CONVENTION_PATH" << EOF
# ${TEAM_NAME_CAP} Conventions

Standards for all ${TEAM_NAME_CAP} Team outputs.

---

## 1. [Convention Category]

### 1.1 [Sub-category]

**Standard:** [What the rule is]

**Rationale:** [Why this matters]

**Examples:**

✅ **Good:**
\`\`\`
[Example of following the standard]
\`\`\`

❌ **Bad:**
\`\`\`
[Example of violating the standard]
\`\`\`

---

## 2. Documentation Standards

All outputs must include:
- Clear descriptions
- Examples where applicable
- References to sources
- Limitations and assumptions

---

## 3. Quality Checklist

Before any output leaves the team, verify:
- [ ] Meets assignment requirements
- [ ] Follows team conventions
- [ ] Documentation complete
- [ ] Quality reviewed
- [ ] Ready for delivery
EOF
        print_success "Created convention file: $CONVENTION_PATH"
    fi
fi

echo ""
print_info "Next steps:"
echo ""
echo "1. Customize the agent file:"
echo "   Edit: $OUTPUT_FILE"
echo "   - Remove instruction block at top"
echo "   - Customize 'Specialist-Specific Guidelines' section"
echo "   - Add domain-specific quality standards"
echo "   - Add workflow examples"
echo ""

if [ "$AGENT_TYPE" = "specialist" ] || [ "$AGENT_TYPE" = "reviewer" ]; then
    echo "2. Update team lead:"
    TEAM_LEAD_FILE="$TEAM_DIR/${TEAM_NAME}_lead.md"
    if [ -f "$TEAM_LEAD_FILE" ]; then
        echo "   Edit: $TEAM_LEAD_FILE"
        echo "   - Add ${AGENT_NAME} to 'Team Members' section"
    else
        print_warning "Team lead file not found: $TEAM_LEAD_FILE"
        echo "   - You may need to create the team lead first"
    fi
    echo ""
fi

if [ "$AGENT_TYPE" = "team-lead" ]; then
    echo "2. Register team with PI:"
    echo "   Edit: $AGENT_DIR/research_lead.md"
    echo "   - Add ${TEAM_NAME_CAP} Team to team structure"
    echo ""
fi

echo "3. Make agent discoverable:"
echo "   Run: ./scripts/symlink_agents.sh .claude/agents"
echo ""

echo "4. Test the agent:"
echo "   - Verify it appears in your platform's agent list"
echo "   - Activate and give it a simple test task"
echo "   - Iterate based on results"
echo ""

print_success "Agent creation complete!"
echo ""
echo "For detailed guidance, see: system/docs/adding_new_agents.md"
