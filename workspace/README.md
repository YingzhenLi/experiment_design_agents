# Workspace

This is your working area for active research projects. Contents are gitignored by default (user-specific).

---

## 📁 Structure

```
workspace/
├── current/     # Current active project
└── archive/     # Completed projects
```

---

## 🚀 Quick Start

### Create a New Project

```bash
../scripts/new_project.sh "your_project_name"
```

This creates `current/` with a clean template:
- `user_brief.md` - Fill this in with your research direction
- `project_status.md` - PI updates this as work progresses
- Team communication directories (math_agents/comms/, etc.)

### Work on Your Project

1. **Edit user_brief.md** with your research goals
2. **Activate the PI** (research_lead agent on your platform)
3. **Answer PI questions** in user_comms/
4. **Monitor progress** in project_status.md
5. **Review outputs** in team comms/ directories

### Archive When Done

```bash
../scripts/archive_project.sh "20260216_project_name"
```

This moves `current/` to `archive/20260216_project_name/`.

---

## 🗂️ What's in current/?

```
current/
├── user_brief.md              # Your research brief (edit this!)
├── project_status.md          # Live dashboard (PI updates)
├── math_agents/comms/         # Math team outputs
├── coding_agents/comms/       # Coding team outputs
├── design_agents/comms/       # Design team outputs
├── communications/            # Cross-team + PI ↔ leads
└── user_comms/                # PI ↔ you
```

---

## 💡 Tips

### Multiple Projects?

You can work on multiple projects by:

**Option 1: Use archive as working area**
```bash
# Create project in archive directly
cp -r ../examples/template_project archive/project_2/
# Work in archive/project_2/
```

**Option 2: Manually manage current/**
```bash
# Save current project elsewhere
mv current/ ../saved_project_1/
# Start new project
../scripts/new_project.sh "project_2"
# Later, swap back
mv current/ ../saved_project_2/
mv ../saved_project_1/ current/
```

**Recommended:** Work on one project at a time in `current/`, archive when done.

### Version Control?

By default, workspace contents are gitignored (too specific to your work).

If you want to version control a project:
```bash
# Initialize git in the project directory
cd current/
git init
git add .
git commit -m "Initial commit"
```

Or track archive:
```bash
# Remove archive from .gitignore
# Edit workspace/.gitignore
```

### Sharing a Project?

```bash
# Copy project to examples with descriptive name
cp -r archive/20260216_my_project ../examples/my_example_project/
# Add README.md explaining what it demonstrates
```

---

## 🔒 Privacy

**workspace/ is gitignored** to protect your work-in-progress and potentially sensitive research.

- ✅ Your active projects stay local
- ✅ No accidental commits of preliminary results
- ✅ Full control over what gets shared

Only share projects when ready (copy to examples/ or version control separately).

---

## 📂 Archive Organization

Suggested archive naming:
- `YYYYMMDD_project_name` - Date + descriptive name
- `20260216_adaptive_reg` - Example
- `2026Q1_survey_transformers` - Quarterly projects

This keeps archives chronological and searchable.

---

## 🛠️ Maintenance

### Cleaning Up

```bash
# Remove old archived projects
rm -rf archive/old_project_name/

# Or move to separate storage
mv archive/old_project/ ~/research_archive/
```

### Starting Fresh

```bash
# Archive current project
../scripts/archive_project.sh "backup_$(date +%Y%m%d)"

# Or just remove it (if not needed)
rm -rf current/
```

Then create a new project with `new_project.sh`.

---

**Remember:** This is YOUR workspace. Organize it however works best for your research workflow!
