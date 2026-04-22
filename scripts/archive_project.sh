#!/bin/bash
# Archives workspace/current/ to workspace/archive/ with a datestamp.
set -e
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ ! -d "$REPO_ROOT/workspace/current" ]; then
  echo "No workspace/current/ found to archive."
  exit 1
fi
ARCHIVE_NAME="project_$(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$REPO_ROOT/workspace/archive"
mv "$REPO_ROOT/workspace/current" "$REPO_ROOT/workspace/archive/$ARCHIVE_NAME"
echo "Archived to workspace/archive/$ARCHIVE_NAME"
