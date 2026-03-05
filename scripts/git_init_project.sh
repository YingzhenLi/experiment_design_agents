#!/bin/bash
# Initialize a git repo for a research project.
# Usage: git_init_project.sh <project-dir> [--remote <url>]
# Called by: new_project.sh (user)

set -e

PROJECT_DIR="$1"
REMOTE_URL=""

shift
while [[ $# -gt 0 ]]; do
    case "$1" in
        --remote) REMOTE_URL="$2"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

if [ -z "$PROJECT_DIR" ]; then
    echo "Usage: git_init_project.sh <project-dir> [--remote <url>]"
    exit 1
fi

if [ ! -d "$PROJECT_DIR" ]; then
    echo "Error: directory does not exist: $PROJECT_DIR" >&2
    exit 1
fi

cd "$PROJECT_DIR"

git init -b main
git config user.email "research-system@local"
git config user.name "Research System"

# Project-level .gitignore — research-lead and code-lead should refine this
# during Phase 0 and record decisions in project_status.md
cat > .gitignore << 'EOF'
# Worktrees (managed by git_tracking scripts)
tasks/*
!tasks/.gitkeep

# PR files (transient scaffolding, not part of project history)
prs/*
!prs/.gitkeep

# Python
__pycache__/
*.pyc
*.pyo
.ipynb_checkpoints/

# Large experimental outputs — edit as agreed during Phase 0
*.pkl
*.pt
*.pth
*.h5
*.hdf5
*.npz
*.npy
*.ckpt
*.safetensors

# Experiment run artifacts
wandb/
mlruns/
lightning_logs/
runs/

# OS
.DS_Store
Thumbs.db

# Editors
.vscode/
.idea/
EOF

# Create required directories with placeholders
mkdir -p prs tasks
touch prs/.gitkeep tasks/.gitkeep

# Stage .gitignore and the directory placeholders only (not project files yet —
# those are committed by begin_tracking.sh after Phase 0)
git add .gitignore prs/.gitkeep tasks/.gitkeep
git commit --allow-empty -m "[research-system] chore: initial project scaffold"

if [ -n "$REMOTE_URL" ]; then
    git remote add origin "$REMOTE_URL"
    echo "Remote configured: $REMOTE_URL"
fi

echo ""
echo "Git repo initialized at: $PROJECT_DIR"
echo "Initial commit created on: main"
echo ""
echo "Next: research-lead calls begin_tracking.sh after Phase 0 completes."
