#!/bin/bash
# Archive a completed project
# Usage: ./scripts/archive_project.sh <archive_name>
# Example: ./scripts/archive_project.sh "20260216_wgf_model"

set -e

ARCHIVE_NAME="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
WORKSPACE_DIR="$PROJECT_ROOT/workspace/current"
ARCHIVE_DIR="$PROJECT_ROOT/workspace/archive"

if [ -z "$ARCHIVE_NAME" ]; then
    echo "Usage: ./scripts/archive_project.sh <archive_name>"
    echo "Example: ./scripts/archive_project.sh \"20260216_wgf_model\""
    echo ""
    echo "Suggested naming: YYYYMMDD_project_name"
    exit 1
fi

if [ ! -d "$WORKSPACE_DIR" ]; then
    echo "❌ Error: workspace/current/ does not exist"
    echo "Nothing to archive."
    exit 1
fi

if [ ! "$(ls -A "$WORKSPACE_DIR")" ]; then
    echo "❌ Error: workspace/current/ is empty"
    echo "Nothing to archive."
    exit 1
fi

ARCHIVE_PATH="$ARCHIVE_DIR/$ARCHIVE_NAME"

if [ -d "$ARCHIVE_PATH" ]; then
    echo "⚠️  Warning: Archive already exists: $ARCHIVE_NAME"
    read -p "Overwrite? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Cancelled."
        exit 1
    fi
    rm -rf "$ARCHIVE_PATH"
fi

echo "Archiving current project to: $ARCHIVE_NAME"

# Create archive directory if it doesn't exist
mkdir -p "$ARCHIVE_DIR"

# Final git snapshot + worktree cleanup (if project has git tracking)
if [ -d "$WORKSPACE_DIR/.git" ]; then
    cd "$WORKSPACE_DIR"
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

    # Final commit
    "$SCRIPT_DIR/snapshot.sh" "[research-lead] chore: final snapshot before archive" 2>/dev/null \
        || echo "  (nothing to snapshot — working tree clean)"

    # Detach any remaining worktrees cleanly
    git worktree prune 2>/dev/null || true

    cd "$PROJECT_ROOT"
fi

# Move workspace/current to archive
mv "$WORKSPACE_DIR" "$ARCHIVE_PATH"

echo ""
echo "✅ Project archived successfully!"
echo ""
echo "📁 Location: workspace/archive/$ARCHIVE_NAME/"
echo ""
echo "The workspace/current/ directory is now empty."
echo ""
echo "Next steps:"
echo "  - Start a new project: ./scripts/new_project.sh \"new_project_name\""
echo "  - Or manually copy files to workspace/current/"
echo ""
