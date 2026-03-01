# System User Manual

A guide for researchers using the multi-agent research team system.

**Last updated:** 2026-03-01
**See also:**
- `system/docs/research-user-manual.md` — research process phases, PI interaction, protocol quick-reference
- `system/protocols/research_process_protocol.md` — full protocol text (Protocols 0–12)
- `system/protocols/pi_communication_protocol.md` — COMMAND vs suggestion rules

---

## 1. Introduction

This system is a **multi-agent research team** defined entirely in markdown files. It coordinates specialised teams — Math, Coding, and optionally Design — under a Principal Investigator (PI) to produce research outputs: papers, interactive demos, code repositories, reports, and visualisations.

**What are "agents" here?** Each agent is an AI assistant (like Claude, GPT, or Gemini) that reads its instructions from a markdown file. The file defines the agent's expertise, workflow, communication protocols, and quality standards. When you activate an agent on your chosen AI platform, it behaves according to those instructions — writing proofs, implementing code, reviewing designs, or coordinating the team.

**How do agents collaborate?** Agents communicate by reading and writing markdown files in shared directories. The research-lead reads your brief, assigns tasks to team leads, and team leads delegate to specialists. Reports, reviews, and status updates all flow through these files — no special infrastructure required.

**Platform-agnostic.** These agent files work with any AI coding assistant that supports custom instructions: Claude Code, GPT Codex, Gemini CLI / Antigravity, or similar tools. See Section 2 for platform-specific setup.

**Research process protocols.** The system follows a set of established protocols governing assumption management, red-team review, phase transitions, testing, and PI communication. These are documented in `system/protocols/` and summarised in `system/docs/research-user-manual.md`.

---

## 2. Platform Setup

Each agent is a markdown file with YAML frontmatter (`name`, `description`, `tools`, `model`, `goal`, `role`) and detailed instructions in the body. The setup process involves placing these files where your platform can discover them. See `system/docs/glossary.md` > "Platform Compatibility" for field definitions.

### 2.0 Directory Structure — Important Note

Most platforms discover agents by scanning a **flat directory** (e.g., `.claude/agents/` or `.gemini/agents/`). They typically do **not** scan subdirectories recursively. This means placing files in `.gemini/agents/math_agents/math_gpt.md` would result in that agent **not being discovered**.

Your project stores agent files in a team-based hierarchy (`math_agents/`, `coding_agents/`, `design_agents/`). There are three ways to bridge this with platform agent directories:

**Option A: Symlinks (recommended).** Keep agent files in the project tree as the source of truth and create symlinks in the platform's agents directory:

```bash
PLATFORM_DIR=".gemini/agents"   # or .claude/agents
mkdir -p "$PLATFORM_DIR"
for f in research_lead.md math_agents/*.md coding_agents/*.md design_agents/*.md; do
  ln -sf "$(cd "$(dirname "$f")" && pwd)/$(basename "$f")" "$PLATFORM_DIR/$(basename "$f")"
done
```

This preserves your team directory structure while making all agents discoverable.

**Option B: Setup script.** Create a `setup_agents.sh` that copies agent files into the platform directory. Run it once when setting up, and again if agent files change:

```bash
#!/bin/bash
PLATFORM_DIR="${1:-.gemini/agents}"
mkdir -p "$PLATFORM_DIR"
cp research_lead.md "$PLATFORM_DIR/"
cp math_agents/*.md "$PLATFORM_DIR/"
cp coding_agents/*.md "$PLATFORM_DIR/"
cp design_agents/*.md "$PLATFORM_DIR/"
echo "Copied $(ls "$PLATFORM_DIR"/*.md | wc -l) agent files to $PLATFORM_DIR/"
```

**Option C: In-place reference via project context.** Some platforms can load agent instructions from anywhere if referenced in the project context file. For example, Gemini CLI's `GEMINI.md` supports `@./math_agents/math_gpt.md` import syntax, and Claude Code's `CLAUDE.md` can instruct the main agent to read specific files. This avoids copying or symlinking but relies on the main agent to delegate manually rather than auto-discovering agents.

The platform-specific instructions below assume you have already made the agent files discoverable using one of these methods.

### 2.1 Claude Code

Claude Code natively supports agent markdown files via its **subagent** system.

**Step 1: Create the agents directory**

```
mkdir -p .claude/agents
```

**Step 2: Copy or symlink agent files**

```
cp research_lead.md .claude/agents/
cp math_agents/math_lead.md math_agents/math_gpt.md ... .claude/agents/
cp coding_agents/code_lead.md coding_agents/ai_architect.md ... .claude/agents/
cp design_agents/design_lead.md design_agents/visual_designer.md ... .claude/agents/
```

**Step 3: Verify frontmatter compatibility.** Claude Code subagents recognise these frontmatter fields directly:

| Your field | Claude Code field | Notes |
|------------|-------------------|-------|
| `name` | `name` | Direct match |
| `description` | `description` | Used for automatic delegation |
| `tools` | `tools` | `Read, Write, Grep, Glob` are native Claude Code tool names |
| `model` | `model` | Use `inherit`, `sonnet`, `opus`, or `haiku`. For non-Claude models, the platform will use `inherit` |
| `goal` | — | Include in the markdown body (already there) |
| `role` | — | Include in the markdown body (already there) |

**Step 4: Add project context.** Create a `CLAUDE.md` at the project root referencing the agent system, communication conventions, and glossary.

**Step 5: Launch.** Run `claude` in the project directory. Agents are auto-discovered. Ask Claude to "use the research_lead agent to review the brief" or let it delegate automatically based on task descriptions.

### 2.2 GPT Codex

GPT Codex supports custom agents through three mechanisms. The recommended approach combines **Skills** for agent definitions with **AGENTS.md** for shared context.

**Step 1: Create skill directories** (one per agent)

```
mkdir -p .agents/skills/research-lead
mkdir -p .agents/skills/math-lead
mkdir -p .agents/skills/math-gpt
# ... repeat for all agents
```

**Step 2: Copy agent files as SKILL.md**

```
cp research_lead.md .agents/skills/research-lead/SKILL.md
cp math_agents/math_lead.md .agents/skills/math-lead/SKILL.md
# ... repeat for all agents
```

Codex Skills require `name` and `description` in the frontmatter (already present). The `tools`, `model`, `goal`, and `role` fields are not parsed from frontmatter — they are read from the markdown body, where they are already documented.

**Step 3: Add shared context.** Place an `AGENTS.md` at the project root with communication protocols and quality standards. Add team-level `AGENTS.md` files in each team directory.

**Step 4: Configure model and tools** in `~/.codex/config.toml`:

```toml
model = "gpt-5-codex"
project_doc_max_bytes = 65536
```

Per-agent model selection requires the **Agents SDK** (Python). For single-agent use, invoke skills directly with `/skills` or `$skill-name` in the CLI.

**Step 5: For multi-agent orchestration**, use the OpenAI Agents SDK with `codex mcp-server` to define handoffs between agents programmatically.

### 2.3 Gemini CLI / Antigravity

**Gemini CLI** has native sub-agent support that closely matches this system's format.

**Step 1: Enable sub-agents.** Edit `~/.gemini/settings.json`:

```json
{ "experimental": { "enableAgents": true } }
```

**Step 2: Create the agents directory and copy files**

```
mkdir -p .gemini/agents
cp research_lead.md .gemini/agents/
cp math_agents/*.md .gemini/agents/
cp coding_agents/*.md .gemini/agents/
cp design_agents/*.md .gemini/agents/
```

**Step 3: Adapt tool names in frontmatter.** Gemini CLI uses different tool names:

| Your tool | Gemini CLI tool |
|-----------|----------------|
| `Read` | `read_file` |
| `Write` | `write_file` |
| `Grep` | `run_shell_command` (with grep/rg) |
| `Glob` | `run_shell_command` (with glob patterns) |

Update the `tools:` line in each frontmatter, or instruct agents in the body to use shell commands for search.

**Step 4: Set models.** Replace `model: inherit` with your preferred Gemini model (e.g., `gemini-2.5-pro`), or omit the field to inherit.

**Step 5: Add project context.** Create a `GEMINI.md` at the project root. Use `@./glossary.md` import syntax to reference shared files.

**For Google Antigravity** (the IDE), convert agents to Skills: place each as `.agent/skills/<agent-name>/SKILL.md`. Only `name` and `description` are parsed from frontmatter; `tools`, `model`, `goal`, and `role` should remain in the body.

---

## 3. Quick Start

Once your platform is set up (Section 2), follow these steps to run a research project:

**Step 1: Fill in `user_brief.md`.** Describe your research direction, scope, constraints, expected deliverables, and key references. Be specific — the research-lead will ask clarifying questions, but a thorough brief saves iterations.

**Step 2: Set model preferences (optional).** In the "Model Preferences" table in `user_brief.md`, override default model assignments for any agent.

**Step 3: Activate the research-lead.** Load or invoke `research_lead.md` on your platform. Before reading the brief, the research-lead asks two questions in a single message:
1. **Project mode** — POC / Internal report / Full deliverable (governs which protocols activate)
2. **Deliverable format** — LaTeX/PDF / HTML interactive demo / Other (only if full deliverable)

**Step 4: Phase 0 review.** The research-lead prepares a single document (`communications/phase0_review_<date>.md`) covering source material audit, assumption registry, and protocol activation recommendation. You confirm within 3 hours (or the research-lead proceeds with proposed defaults).

**Step 5: Monitor progress.** Check `project_status.md` for team status and items awaiting your input. The research-lead surfaces decisions to you via `user_comms/`.

**Step 6: Respond to checkpoints.** Mid-phase checkpoints have a 24-hour response window. Gated tasks cannot proceed until you respond.

---

## 4. Giving Instructions — COMMAND vs Suggestion

All your messages to the system follow one of two rules. Full details in `system/protocols/pi_communication_protocol.md`.

**Default — Suggestion:** The research-lead writes an interpretation of what will change and what will not change, and waits for your confirmation before the team acts. This prevents teams from adding elements you did not ask for.

**COMMAND:** Prefix your message with `COMMAND:` for strict, exact execution with no interpretation step and no additions.

```
COMMAND: remove oracle V_TU from the paper entirely.
```

The research-lead repeats the command verbatim and implements exactly as stated.

---

## 5. Team Structure

```
                      ┌─────────┐
                      │  User   │
                      └────┬────┘
                           │
                      ┌────▼────┐
                      │Research │  research_lead
                      │  Lead   │
                      └────┬────┘
           ┌───────────────┼───────────────┐
      ┌────▼────┐     ┌────▼────┐     ┌────▼────┐
      │Math Lead│     │Code Lead│     │Design   │ (optional)
      └────┬────┘     └────┬────┘     └────┬────┘
           │               │               │
    ┌──────┼──────┐   ┌────┼────────┐  ┌───┼───────┐
    │  Specialists │   │ Specialists│  │Specialists│
    │  + Reviewer  │   │ + Reviewer │  │+ Reviewer │
    └──────────────┘   └────────────┘  └───────────┘
```

**Team composition is decided per project.** At the start of each project (pre-Phase-0), the research-lead infers required teams from the brief and the project mode. The Design team is only activated when a visual or interactive deliverable is in scope. POC projects may use a single team.

### Agent roster

| Agent | Team | Role |
|---|---|---|
| research_lead | — | PI coordinator; interfaces with user |
| math_lead | Math | Coordinates proofs; owns definitions.md and glossary |
| math_gpt | Math | Symbolic derivations, proofs |
| math_gemini | Math | Numerical simulations, convergence analysis |
| math_proof_checker | Math | Formal proof verification |
| math_discussian | Math | Mathematical discussion and synthesis |
| math_team_reviewer | Math | Quality gate for math outputs |
| code_lead | Coding | Sprint planning, engineering task assignment |
| ai_architect | Coding | System and model architecture design |
| ai_engineer | Coding | Model training, experiment tracking |
| data_engineer | Coding | Data pipelines, ETL |
| software_engineer | Coding | Application code, APIs |
| testing_engineer | Coding | Test suites, CI pipelines |
| mlops_engineer | Coding | Deployment, monitoring |
| code_reviewer | Coding | Code review (never writes code) |
| code_team_reviewer | Coding | Quality gate for coding outputs |
| design_lead | Design | Design system management (optional) |
| visual_designer | Design | Publication-quality figures, charts |
| web_developer | Design | Semantic HTML, web components |
| math_visualizer | Design | LaTeX/TikZ figures, algorithm diagrams |
| ui_designer | Design | Interactive UIs, dashboards |
| design_team_reviewer | Design | Quality gate for design outputs |

> *Why separate leads and reviewers?* Leads plan and assign work; reviewers independently verify quality. This separation prevents the planner from also being the judge of their own plan.

---

## 6. How Communication Works

```
  User ◄──────► Research-lead ◄──────► Team Leads ◄──────► Specialists
(user_comms/)      (communications/)    (<team>/comms/)      + Reviewers
```

| Path | Directory | Example files |
|---|---|---|
| User ↔ Research-lead | `user_comms/` | question docs, `<title>_answered.md`, escalations |
| Research-lead ↔ Team Leads | `communications/` | work packages, handoffs, handoff acks |
| Within a team | `<team>/comms/` | task lists, agent reports, reviews |
| Cross-team | `communications/` | interface spec, gap statement, glossary |

**Question documents.** When the research-lead files questions for you in `user_comms/`, they are named `<title>.md`. After you answer, the file is renamed `<title>_answered.md`. Two paths:
- **Path A:** Edit the file directly, then tell the research-lead "I've finished editing [filename]."
- **Path B:** Answer in conversation — the research-lead transcribes and asks you to confirm before renaming (unless you have opted out for the session).

---

## 7. Project Lifecycle

The research system follows a **4-phase model**:

| Phase | Name | What happens |
|---|---|---|
| Pre-0 | **Mode & Format** | Research-lead asks project mode + deliverable format (one message, before reading brief) |
| 0 | **Planning** | Source material audit, assumption registry, protocol activation — batched into one PI review document; 3-hour response window |
| 1 | **Mathematics** | Derivations, proofs; dual outputs (derivation journal + publication-ready document); red-team review at phase end |
| 2 | **Code and Experiments** | Implementation, testing, experiments; gap statement filed before Phase 3 |
| 3 | **Deliverable Production** | Paper / interactive demo / report in declared format; claims governed by gap statement; red-team review before PI submission (full deliverable mode only) |

Followed by an optional **post-project feedback loop** (see `system/docs/research-user-manual.md` Section 7) that updates the system protocols for future projects.

**Phases scale to project mode:**
- POC: Pre-0 + Phase 0 + Phase 1 (or Phase 2) only
- Internal report: Pre-0 + Phases 0–3, partial protocol set
- Full deliverable: Pre-0 + Phases 0–3, full protocol set

---

## 8. Process Protocols

The research system follows 12 established protocols plus the PI communication protocol. Protocols govern:
- Assumption management and PI sign-off (Protocols 0, 1, 1b)
- Red-team review and escalation (Protocol 2, 2b)
- Mid-phase checkpoints and handoffs (Protocols 3, 3b)
- Surfacing gaps to the PI (Protocol 4)
- Theory-experiment alignment (Protocol 5)
- Implementation documentation (Protocol 6)
- Mathematical single source of truth (Protocols 7, 8)
- Implementability and testing (Protocols 9, 12)
- Audit trail (Protocols 10, 11)

**Full text:** `system/protocols/research_process_protocol.md`
**PI communication rules:** `system/protocols/pi_communication_protocol.md`
**Quick-reference table:** `system/docs/research-user-manual.md` Section 8

---

## 9. Your Responsibilities

As the user, you are the ultimate authority. Your primary touchpoints:

1. **Answer pre-Phase-0 questions.** Project mode + deliverable format. One message, before any work begins.
2. **Review the Phase 0 document within 3 hours.** Covers source audit, assumption registry, protocol activation. Silence = proceed with defaults.
3. **Respond to mid-phase checkpoints within 24 hours.** Gated tasks cannot proceed until you clear them.
4. **Use COMMAND for strict execution, suggestion for discussion.** See Section 4.
5. **Read the gap statement before Phase 3.** Flag any "should claim" statement that seems too strong or too weak.

**You can also:**
- Read any file in the system at any time (full transparency)
- Override any research-lead or team lead decision
- Change scope mid-project (update `user_brief.md` and notify the research-lead)

---

## 10. Key Files Reference

### System Files (`system/`)

| File | Purpose |
|---|---|
| `system/protocols/research_process_protocol.md` | Protocols 0–12 (full text) |
| `system/protocols/pi_communication_protocol.md` | COMMAND vs suggestion vs question doc rules |
| `system/docs/research-user-manual.md` | PI-facing process manual (phases, protocol quick-reference) |
| `system/docs/system-user-manual.md` | This file — platform setup and system overview |
| `system/docs/glossary.md` | Platform compatibility, agent field definitions |

### Per-Project Files (workspace)

| Path | Purpose |
|---|---|
| `user_brief.md` | Research direction, scope, model preferences |
| `project_status.md` | Live dashboard |
| `communications/phase0_review_<date>.md` | Phase 0 batched confirmation |
| `communications/experiment_gap_statement_<date>.md` | Read before Phase 3 |
| `user_comms/` | User ↔ research-lead (questions, answered docs, escalations) |
| `audit/full_trace.md` | Complete decision record |
| `discarded/registry.md` | Index of removed results |

### Team Directories

| Path | Contents |
|---|---|
| `math_agents/` | Math agent definitions |
| `math_agents/comms/` | Math task lists, reports, `definitions.md` |
| `coding_agents/` | Coding agent definitions |
| `coding_agents/comms/` | Coding task lists, reports, code |
| `design_agents/` | Design agent definitions (if Design team active) |

---

## 11. Customisation

### Model Preferences

Edit the "Model Preferences" table in `user_brief.md` to override default model assignments:

| Agent | Default | Override with |
|---|---|---|
| math_gpt | gpt-5.2 | Any model your platform supports |
| math_gemini | gemini-3-flash | Any model your platform supports |
| All others | inherit (orchestrator's model) | Any model your platform supports |

The research-lead checks this table at Phase 0 and configures agents accordingly.

### Conventions Files

Each team has a conventions file with sensible defaults:
- `math_agents/math-conventions.md` — LaTeX notation, proof format, variable naming
- `coding_agents/code-conventions.md` — Python standards, commit conventions, testing
- `design_agents/design-conventions.md` — Colour palette, typography, figure dimensions

Edit these before starting a project to match your preferences.

### Adding or Removing Teams Mid-Project

Tell the research-lead as a suggestion or COMMAND. The research-lead coordinates with the relevant team lead to onboard or wind down the team and update task assignments.

---

## 12. FAQ

**How do I know what the team is working on?**
Check `project_status.md` for a summary. For detail, read the active task lists in each team's `comms/` directory.

**An agent seems stuck — what do I do?**
Check `user_comms/` for an escalation file. If none exists, the team's internal resolution process may still be running. If you want to intervene, write to `user_comms/` or send a message to the research-lead.

**I want to change scope mid-project.**
Update `user_brief.md` and tell the research-lead (as a suggestion or COMMAND). The research-lead will assess the impact on assumptions and work packages, and may trigger a mid-phase checkpoint.

**What is the difference between a suggestion and a COMMAND?**
A suggestion triggers the research-lead to write an interpretation and wait for your confirmation. A COMMAND is executed exactly as stated, no interpretation. See Section 4 and `system/protocols/pi_communication_protocol.md`.

**What happens if I don't respond within 3 hours to the Phase 0 document?**
The research-lead proceeds with the proposed defaults and logs them in `audit/full_trace.md`. You can still override defaults as a suggestion at any later point.

**What is the `discarded/registry.md` file?**
Every result, derivation, experiment, or section removed from the active work is registered there with a timestamp and reason. Original files stay in place — the registry is just an index.

**What are the `[VERIFY]` and `[ASSUMPTION]` tags in math files?**
Math agents use these to flag claims they are not fully confident about. At the math handoff, every `[VERIFY]` item must be listed with a disposition: RESOLVED, SCOPED, or ESCALATE. You only need to act on ESCALATE items.

**How do I start a new project?**
1. Archive or clear `user_comms/`, `communications/`, `math_agents/comms/`, `coding_agents/comms/`
2. Reset `project_status.md`
3. Fill in a new `user_brief.md`
4. Activate the research-lead — it will ask the pre-Phase-0 questions before reading the brief
