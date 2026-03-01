# Markdown-based Agent Research System

A markdown-based multi-agent research system which has been tested mainly on Claude Code but also works for GPT Codex. Coordinates a PI (research lead), math specialists, coding engineers, and an optional design team to produce research outputs — papers, code, visualizations, interactive demos — under your direction.

**Development status: On-going**

---

## What it does

You act as the Principal Investigator. You write a brief; the system's `research-lead` agent reads it, asks clarifying questions, proposes a plan, and then coordinates specialist teams to execute. All communication, math derivations, code outputs, and decisions are recorded in structured files you can read and review at any time.

**Three project modes** let you scope the effort before Phase 0 even begins:

| Mode | When to use | Protocols active |
|------|-------------|-----------------|
| **POC** | Quick feasibility check | Core protocols only |
| **Internal report** | Team-internal writeup | Partial extensions |
| **Full deliverable** | Paper, demo, or external report | All protocols |

**4-phase lifecycle:**

```
Pre-0  →  Phase 0  →  Phase 1/2  →  Phase 3
 │            │            │              │
 Ask mode   Planning   Math + Code   Paper / Demo
 & format   + brief     execution    + revision
```

**PI communication protocol** (no ambiguity about what gets implemented):
- Default input = a *suggestion*: the team writes an interpretation, waits for your confirmation, then executes
- `COMMAND: ...` = exact implementation, no additions, no judgment overlaid

---

## Setup

### Prerequisites

- [Claude Code](https://docs.anthropic.com/claude-code) installed and authenticated
  - Codex and Gemini Anti-gravity should also work, not fully tested yet for Gemini Anti-gravity.
- Python ≥ 3.10 (for code projects)
- Latex packages
- A conda or venv environment for running experiments
  - Current development has been tested based on python-based projects.

### 1. Clone the repository

```bash
git clone <repo-url> agent_research_system
cd agent_research_system
```

### 2. Register agents with Claude Code

```bash
./scripts/symlink_agents.sh .claude/agents
```

This creates symlinks so Claude Code sees all 26 agents. Symlinks mean agent updates are picked up automatically — no re-registration needed.

For other platforms (copies instead of symlinks):

```bash
./scripts/setup_agents.sh .platform/agents
```

### 3. Verify agent registration

```bash
./scripts/validate_agent.sh research-lead
```

---

## Quick start

### Create a project

```bash
./scripts/new_project.sh "your_project_name"
```

This creates `workspace/current/` from the template.

### Fill in your brief

Edit `workspace/current/user_brief.md`. The brief covers:
- Research direction and goals
- Scope and constraints
- Expected deliverables
- Key references

### Activate the PI

In Claude Code, start a session and load the `research-lead` agent (or just mention research-lead in chat). It will:

1. Ask two pre-Phase-0 questions (project mode + deliverable format)
2. Read your brief
3. Propose which teams are needed and which protocols activate
4. Start Phase 0: planning and clarification

### Monitor progress

`workspace/current/project_status.md` — live dashboard
`workspace/current/audit/full_trace.md` — full decision log
`workspace/current/communications/` — all inter-team handoffs

### Archive when done

```bash
./scripts/archive_project.sh "project_name"
```
Or you can just chat with the coding CLI and ask it to help you archive your work. By default it will archive the project to `workspace/archive/`.

---

## Directory structure

```
agent_markdown/
├── system/                  # Core system — reusable across projects
│   ├── agents/
│   │   ├── research-lead.md         # PI agent
│   │   ├── math_agents/             # 7 math specialists
│   │   ├── coding_agents/           # 12 coding specialists
│   │   └── design_agents/           # 6 design specialists (optional team)
│   ├── protocols/
│   │   ├── research_process_protocol.md   # 12 process protocols
│   │   ├── pi_communication_protocol.md   # COMMAND / suggestion rules
│   │   └── ...                            # audit, citation, verification
│   ├── conventions/                 # Math, code, design conventions
│   └── templates/                   # user-brief, project-status, agent templates
│
├── docs/                    # Human-readable documentation
│   ├── system-user-manual.md        # Platform setup guide
│   ├── research-user-manual.md      # Researcher workflow guide
│   ├── glossary.md
│   ├── adding-new-agents.md
│   └── ANTIGRAVITY.md               # Platform-specific instructions
│
├── examples/
│   └── template_project/            # Clean starting template
│
├── workspace/               # Your active work (gitignored)
│   ├── current/             # Active project
│   └── archive/             # Completed projects
│
└── scripts/
    ├── new_project.sh
    ├── archive_project.sh
    ├── symlink_agents.sh
    ├── setup_agents.sh
    ├── new_agent.sh
    └── validate_agent.sh
```

---

## Agent roster

**26 agents total.** Not all are needed for every project — the PI proposes which teams activate based on your brief and chosen mode.

| Team | Agents | Notes |
|------|--------|-------|
| PI | research-lead | Always active |
| Math | math-lead, math-gpt, math-gemini, math-discussian, math-proof-checker, math-team-reviewer, literature-specialist | Activated for theory-heavy projects |
| Coding | code-lead, software-engineer, ai-engineer, ai-architect, data-engineer, experiment-tracker, hyperparameter-tuner, mlops-engineer, statistical-analyst, testing-engineer, code-reviewer, code-team-reviewer | Activated for implementation projects |
| Design | design-lead, visual-designer, ui-designer, web-developer, math-visualizer, design-team-reviewer | **Optional** — activated for papers, demos, dashboards |

---

## Documentation

| Doc | Contents |
|-----|----------|
| [System user manual](docs/system-user-manual.md) | Platform setup, agent registration, scripts |
| [Research user manual](docs/research-user-manual.md) | Phases 0–3 walkthrough, protocol quick-reference |
| [Glossary](docs/glossary.md) | Terminology and platform compatibility notes |
| [Adding new agents](docs/adding-new-agents.md) | How to extend the roster |
| [Platform setup](docs/ANTIGRAVITY.md) | Claude Code, Gemini CLI, and other platforms |

---

## Extending the system

### Add a specialist to an existing team

```bash
./scripts/new_agent.sh specialist coding pytorch-expert
```

### Add a full new team

```bash
./scripts/new_agent.sh team-lead physics physics-lead
./scripts/new_agent.sh specialist physics simulation-expert
./scripts/new_agent.sh reviewer physics physics-team-reviewer
```

Agent templates are in `system/templates/`:
- `agent-template-specialist.md`
- `agent-template-team-lead.md`
- `agent-template-reviewer.md`

See [adding-new-agents.md](docs/adding-new-agents.md) for the full guide, including how to wire a new team into the PI's coordination logic.

### Validate a new agent

```bash
./scripts/validate_agent.sh physics-lead
```

---

## For developers

System improvements live in `development/` (gitignored — not tracked in this repo). The `system/` directory is the stable, versioned core.

Key extension points:
- **New protocol:** Add a `.md` file to `system/protocols/` and reference it from `research_process_protocol.md`
- **New convention:** Add to `system/conventions/` and update the relevant team-lead agent
- **New template:** Add to `system/templates/`

Team conventions (notation standards, code style, design tokens) are in `system/conventions/`. These are loaded by team-lead agents at the start of each phase.

---

## License

MIT

## Contributing

Contact Yingzhen Li (liyzhen2@gmail.com).
