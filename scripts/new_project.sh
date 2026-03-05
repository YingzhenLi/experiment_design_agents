#!/bin/bash
# Create a new project from template
# Usage: ./scripts/new_project.sh <project_name> [--remote <url>]
# Example: ./scripts/new_project.sh "adaptive_regularization"
# Example: ./scripts/new_project.sh "adaptive_regularization" --remote https://github.com/user/repo.git

set -e

PROJECT_NAME="$1"
REMOTE_URL=""

shift
while [[ $# -gt 0 ]]; do
    case "$1" in
        --remote) REMOTE_URL="$2"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TEMPLATE_DIR="$PROJECT_ROOT/examples/template_project"
WORKSPACE_DIR="$PROJECT_ROOT/workspace/current"

if [ -z "$PROJECT_NAME" ]; then
    echo "Usage: ./scripts/new_project.sh <project_name> [--remote <url>]"
    echo "Example: ./scripts/new_project.sh \"adaptive_regularization\""
    exit 1
fi

echo "Creating new project: $PROJECT_NAME"
echo ""

# Check if workspace/current exists and has files
if [ -d "$WORKSPACE_DIR" ] && [ "$(ls -A "$WORKSPACE_DIR")" ]; then
    echo "⚠️  Warning: workspace/current/ is not empty"
    echo ""
    echo "Archive current project first:"
    echo "  ./scripts/archive_project.sh \"$(date +%Y%m%d)_old_project\""
    echo ""
    read -p "Continue anyway and overwrite? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Cancelled."
        exit 1
    fi
    rm -rf "$WORKSPACE_DIR"
fi

# Create workspace/current from template
echo "Copying template to workspace/current/..."
mkdir -p "$WORKSPACE_DIR"
cp -r "$TEMPLATE_DIR"/* "$WORKSPACE_DIR"/

# Update user_brief with project name
if [ -f "$WORKSPACE_DIR/user_brief.md" ]; then
    sed -i.bak "s/# User Brief/# User Brief - $PROJECT_NAME/" "$WORKSPACE_DIR/user_brief.md"
    rm -f "$WORKSPACE_DIR/user_brief.md.bak"
fi

# Update project_status with current date
if [ -f "$WORKSPACE_DIR/project_status.md" ]; then
    CURRENT_DATE=$(date "+%Y-%m-%d %H:%M")
    sed -i.bak "s/\[YYYY-MM-DD HH:MM\]/$CURRENT_DATE/" "$WORKSPACE_DIR/project_status.md"
    rm -f "$WORKSPACE_DIR/project_status.md.bak"
fi

# Initialize git tracking for the project
GIT_INIT_ARGS=("$WORKSPACE_DIR")
if [ -n "$REMOTE_URL" ]; then
    GIT_INIT_ARGS+=(--remote "$REMOTE_URL")
fi
"$SCRIPT_DIR/git_init_project.sh" "${GIT_INIT_ARGS[@]}"

echo ""
echo "✅ Project created successfully!"
echo ""
echo "📁 Location: workspace/current/"
echo ""
echo "Next steps:"
echo "  1. Edit workspace/current/user_brief.md with your research direction"
echo "  2. Activate the PI agent: research_lead"
echo "  3. The PI will read the brief, ask clarifying questions (Phase 0)"
echo "  4. At end of Phase 0, research-lead calls: begin_tracking.sh"
echo ""
echo "File structure:"
echo "  workspace/current/"
echo "  ├── user_brief.md         (edit this!)"
echo "  ├── project_status.md      (PI updates this — main branch only)"
echo "  ├── prs/                   (PR files, auto-managed)"
echo "  ├── tasks/                 (worktrees, auto-managed)"
echo "  ├── math_agents/comms/     (math team outputs)"
echo "  ├── coding_agents/comms/   (coding team outputs)"
echo "  ├── design_agents/comms/   (design team outputs)"
echo "  ├── communications/        (cross-team + PI comms)"
echo "  └── user_comms/            (PI ↔ user)"
echo ""
