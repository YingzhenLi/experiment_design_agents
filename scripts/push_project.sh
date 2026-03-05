#!/bin/bash
# Push main branch and tags to the configured remote.
# Usage: push_project.sh [--branch <branch>]
# Called by: user, from workspace/current/

set -e

BRANCH="main"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --branch) BRANCH="$2"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

if [ ! -d ".git" ]; then
    echo "Error: must be run from the project root (workspace/current/)" >&2
    exit 1
fi

if ! git remote -v 2>/dev/null | grep -q origin; then
    echo "Error: no remote 'origin' configured."
    echo ""
    echo "To add a remote:"
    echo "  cd workspace/current/"
    echo "  git remote add origin <url>"
    echo ""
    echo "Or re-create the project with:"
    echo "  new_project.sh <name> --remote <url>"
    exit 1
fi

git push origin "$BRANCH" --tags

echo "Pushed: $BRANCH + tags → origin"
