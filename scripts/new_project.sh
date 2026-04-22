#!/bin/bash
# Creates workspace/current/ from the template project.
set -e
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ -d "$REPO_ROOT/workspace/current" ]; then
  echo "workspace/current/ already exists. Archive it first with archive_project.sh"
  exit 1
fi
cp -r "$REPO_ROOT/workspace/template_project" "$REPO_ROOT/workspace/current"
echo "Created workspace/current/ — fill in user_brief.md to begin"
