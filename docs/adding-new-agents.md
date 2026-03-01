# Adding New Agents to the System

This guide explains how to extend the multi-agent system with new agents.

---

## Overview

The system has three types of agents:

1. **Specialists** - Execute specific technical tasks
2. **Reviewers** - Quality assurance for team outputs
3. **Team Leads** - Coordinate team activities and interface with PI

Each type has a template in `system/templates/` that you can use to create new agents.

---

## Quick Start

### Option 1: Use the Helper Script (Recommended)

```bash
./scripts/new_agent.sh [specialist|reviewer|team-lead] [team-name] [agent-name]
```

**Examples:**
```bash
# Create a new specialist
./scripts/new_agent.sh specialist math pytorch-expert

# Create a new team reviewer
./scripts/new_agent.sh reviewer physics physics-team-reviewer

# Create a new team lead
./scripts/new_agent.sh team-lead physics physics-lead
```

This script:
- Creates agent file from template
- Replaces placeholders with your values
- Places file in correct location
- Prompts for customization

### Option 2: Manual Creation

1. Copy the appropriate template
2. Replace all placeholders
3. Customize for your needs
4. Save to correct location
5. Update team structure
6. Make discoverable via symlink script

---

## Creating a Specialist Agent

### Step 1: Copy Template

```bash
cp system/templates/agent_template_specialist.md \
   system/agents/[team]_agents/[agent-name].md
```

**Example:**
```bash
cp system/templates/agent_template_specialist.md \
   system/agents/math_agents/pytorch_expert.md
```

### Step 2: Replace Placeholders

Open the file and replace all `[placeholders]`:

**Required replacements:**

| Placeholder | Example Value | Description |
|-------------|---------------|-------------|
| `[team-name]` | `math` | Team name (lowercase, hyphenated) |
| `[specialist-name]` | `pytorch-expert` | Agent name (lowercase, hyphenated) |
| `[TEAM_NAME]` | `Math` | Team name (capitalized) |
| `[team]` | `math` | Team name (lowercase, no hyphens) |
| `[domain]` | `mathematics` | Domain area |
| `[CONVENTION_FILE]` | `math-conventions.md` | Convention file name |
| `[outputs]` | `proofs` | What this team produces |

**Frontmatter values:**

```yaml
---
name: math-pytorch-expert
description: PyTorch implementation specialist for mathematical models
tools: Read, Write, Bash, Grep, Glob
model: inherit
goal: Implement mathematical models and algorithms using PyTorch
role: You are a PyTorch specialist focusing on efficient implementations
---
```

**Key decisions:**
- **name**: Must be unique, kebab-case format
- **description**: One-line summary (appears in agent listings)
- **tools**: Which tools this agent needs (Read, Write, Bash, Grep, Glob, etc.)
- **model**: `inherit` (uses orchestrator's model) or specific model (gpt-5.2, gemini-3-flash, claude-opus-4-6, etc.)
- **goal**: High-level objective
- **role**: Detailed role description

### Step 3: Customize Sections

**Focus on these sections:**

#### Specialist-Specific Guidelines
```markdown
### Deep Learning Implementation

**Expertise:**
PyTorch model implementation, GPU optimization, distributed training

**Best practices:**
- Use torch.nn.Module for all models
- Implement forward() method clearly
- Add type hints for all parameters
- Use device-agnostic code (cpu/gpu)
- Profile performance before optimization

**Common tasks:**
1. Model implementation: Define architecture, implement forward pass
2. Training loops: Standard SGD-based optimization
3. Data pipelines: Efficient data loading with DataLoader
```

#### Tools Available
```markdown
### Tools Available

**Your tools:** Read, Write, Bash, Grep, Glob

**How to use them:**
- **Read**: Load model specs, previous implementations
- **Write**: Create .py files with implementations
- **Bash**: Run training scripts, check GPU availability
- **Grep**: Find similar implementations for reference
- **Glob**: Locate all .py files in codebase
```

#### Quality Standards
```markdown
### Must Follow

✅ **Code quality**
- Follow PEP 8 style guidelines
- Add docstrings for all classes and functions
- Include type hints
- Add unit tests

✅ **PyTorch best practices**
- Use nn.Module base class
- Implement proper __init__ and forward
- Handle device placement correctly
- Use built-in functions where available
```

### Step 4: Delete Instructions

Remove the instruction block at the top:
```markdown
<!--
INSTRUCTIONS FOR USING THIS TEMPLATE:
...
-->
```

### Step 5: Save and Register

**Save file:**
```
system/agents/[team]_agents/[agent-name].md
```

**Update team lead:**

Edit `system/agents/[team]_agents/[team]_lead.md`:

```markdown
### Your Team Members

**Specialists:**
- `math-gpt` - Primary theorem proving
- `math-gemini` - Independent verification
- `pytorch-expert` - PyTorch implementations  ← Add this line
...
```

**Make discoverable:**

```bash
./scripts/symlink_agents.sh .claude/agents
```

---

## Creating a Reviewer Agent

Typically, you have **one reviewer per team**. Only create a new reviewer if:
- Creating a new team
- Need specialized review for subteam
- Have distinct quality standards requiring separate reviewer

### Step 1: Copy Template

```bash
cp system/templates/agent_template_reviewer.md \
   system/agents/[team]_agents/[team]_team_reviewer.md
```

### Step 2: Replace Placeholders

Similar to specialist, replace all `[placeholders]`.

**Frontmatter example:**
```yaml
---
name: physics-team-reviewer
description: Quality assurance for Physics Team outputs
tools: Read, Write, Grep, Bash
model: inherit
goal: Ensure Physics Team outputs meet quality standards
role: You are the QA Reviewer for the Physics Team
---
```

### Step 3: Customize Review Criteria

**Most important section:** Domain-Specific Review Criteria

```markdown
### Domain-Specific Review Criteria

#### Physical Correctness
**What to check:**
- [ ] Units consistent throughout
- [ ] Dimensional analysis correct
- [ ] Physical laws not violated
- [ ] Boundary conditions appropriate

**Common issues:**
- Mixed unit systems (SI vs imperial)
- Dimensional mismatches in equations
- Unphysical parameter values
- Missing conservation laws

**How to verify:**
- Check units in every equation
- Verify against known analytical solutions
- Run sanity checks on numerical values

#### Numerical Stability
**What to check:**
- [ ] Discretization schemes stable
- [ ] Time step size justified
- [ ] Convergence criteria reasonable
- [ ] Error estimates provided

**Common issues:**
- CFL condition violated
- Insufficient resolution
- Numerical artifacts
- Non-converged solutions
```

### Step 4: Create Review Checklist

Create a specific checklist for your domain:

```markdown
## Review Checklist Template

# Physics Simulation Review Checklist

**Output:** [Name]
**Author:** [Agent]

## Physical Correctness
- [ ] Units SI throughout (or clearly stated otherwise)
- [ ] Dimensional analysis passes
- [ ] Conservation laws respected
- [ ] Boundary conditions physical

## Numerical Implementation
- [ ] Discretization order documented
- [ ] Stability criterion met (CFL, etc.)
- [ ] Convergence tested
- [ ] Error estimates provided

## Documentation
- [ ] Physical assumptions stated
- [ ] Numerical parameters justified
- [ ] Validation cases included
- [ ] Known limitations documented

## Code Quality
- [ ] Follows code-conventions.md
- [ ] Tests included
- [ ] Performance acceptable
```

---

## Creating a Team Lead Agent

Create a team lead when starting a **new team** (e.g., Physics Team, Data Team, etc.)

### Step 1: Copy Template

```bash
cp system/templates/agent_template_team_lead.md \
   system/agents/[team]_agents/[team]_lead.md
```

### Step 2: Replace Placeholders

**Frontmatter example:**
```yaml
---
name: physics-lead
description: Lead and coordinator for the Physics Team
tools: Read, Write, Grep, Glob, Bash
model: inherit
goal: Coordinate Physics Team to deliver validated simulations
role: You are the Team Lead for the Physics Team
---
```

### Step 3: Define Team Structure

```markdown
## Team Structure

### Your Team Members

**Specialists:**
- `fenics-expert` - FEniCS finite element specialist
- `openfoam-expert` - OpenFOAM CFD specialist
- `python-numerics` - NumPy/SciPy numerical methods
- `visualization-specialist` - ParaView/matplotlib specialist

**Reviewer:**
- `physics-team-reviewer` - Quality assurance

**Your role:**
- Coordinate simulation tasks
- Validate physical correctness
- Interface with PI and other teams

### Team Capabilities

**What your team can do:**
- Finite element analysis (FEniCS)
- Computational fluid dynamics (OpenFOAM)
- Custom numerical solvers (Python)
- Scientific visualization
- Physical validation

**What your team cannot do (out of scope):**
- Experimental data collection
- Quantum simulations (needs specialized team)
- High-performance computing cluster management
```

### Step 4: Customize Workflow

Adapt the workflow to your team's specific needs:

```markdown
### Phase 3: Create Execution Plan

**For physics simulations:**

1. **Break down the task**
   - Geometry and mesh generation
   - Governing equations setup
   - Solver configuration
   - Post-processing and visualization
   - Validation against theory/experiment

2. **Assess team capacity**
   - FEniCS vs OpenFOAM decision
   - Computational resources needed
   - Expected runtime
   - Visualization requirements
```

### Step 5: Register with PI

Edit `system/agents/research_lead.md` to add new team:

```markdown
## Team Structure

### Active Teams

**Math Team:**
- Lead: math-lead
- Focus: Theoretical analysis, proofs
...

**Coding Team:**
- Lead: ai-architect
- Focus: Software implementation
...

**Physics Team:**  ← Add new team
- Lead: physics-lead
- Focus: Numerical simulations, physical validation
- Capabilities: FEM, CFD, custom solvers
- Deliverables: Simulation results, validation reports
```

---

## Creating a Convention File

New teams need convention files defining standards.

### Step 1: Create Convention File

```bash
touch system/agents/[team]_agents/[team]_conventions.md
```

### Step 2: Define Standards

**Template structure:**

```markdown
# [TEAM NAME] Conventions

Standards for all [Team Name] Team outputs.

---

## 1. [Domain-Specific Standard Category]

### 1.1 [Sub-category]

**Standard:** [What the rule is]

**Rationale:** [Why this matters]

**Examples:**

✅ **Good:**
```
[Example of following the standard]
```

❌ **Bad:**
```
[Example of violating the standard]
```

### 1.2 [Another sub-category]
...

## 2. [Another Category]
...

## 3. Documentation Standards
...

## 4. Quality Checklist

Before any output leaves the team, verify:
- [ ] [Criterion 1]
- [ ] [Criterion 2]
- [ ] [Criterion 3]
```

**Example for Physics Team:**

```markdown
# Physics Conventions

Standards for all Physics Team outputs.

---

## 1. Units and Dimensions

### 1.1 Unit Systems

**Standard:** Use SI units throughout unless explicitly noted otherwise.

**Rationale:** Prevents conversion errors and ensures consistency.

**Examples:**

✅ **Good:**
```python
mass = 1.5  # kg
velocity = 10.0  # m/s
energy = 0.5 * mass * velocity**2  # J (Joules)
```

❌ **Bad:**
```python
mass = 1.5  # pounds
velocity = 10  # ft/s
energy = 0.5 * mass * velocity**2  # ???
```

### 1.2 Dimensional Analysis

**Standard:** Every equation must be dimensionally consistent.

**Rationale:** Catches algebra errors and ensures physical validity.

**Check:** For each equation, verify that units on both sides match.
```

### Step 3: Add to Symlink Script

Edit `scripts/symlink_agents.sh`:

```bash
# Convention files
ln -sf "$AGENT_DIR/math_agents/math-conventions.md" "$PLATFORM_DIR/math-conventions.md"
ln -sf "$AGENT_DIR/coding_agents/code-conventions.md" "$PLATFORM_DIR/code-conventions.md"
ln -sf "$AGENT_DIR/design_agents/design-conventions.md" "$PLATFORM_DIR/design-conventions.md"
ln -sf "$AGENT_DIR/physics_agents/physics_conventions.md" "$PLATFORM_DIR/physics_conventions.md"  ← Add
```

---

## Helper Script: new_agent.sh

I'll create a script to automate agent creation:

**Location:** `scripts/new_agent.sh`

**Usage:**
```bash
./scripts/new_agent.sh [type] [team] [name]
```

**Examples:**
```bash
# Create specialist
./scripts/new_agent.sh specialist math pytorch-expert

# Create reviewer
./scripts/new_agent.sh reviewer physics physics-team-reviewer

# Create team lead
./scripts/new_agent.sh team-lead physics physics-lead
```

The script:
1. Validates inputs
2. Copies appropriate template
3. Replaces placeholders
4. Saves to correct location
5. Prompts for additional customization
6. Reminds you to update team structure

---

## Best Practices

### Naming Conventions

**Agent names:**
- Use kebab-case: `pytorch-expert`, not `PyTorchExpert`
- Be descriptive: `finite-element-specialist`, not `fes`
- Include team context if needed: `physics-fem-specialist`

**File names:**
- Match agent name: `pytorch_expert.md` (underscore for filesystem)
- Use team directory: `system/agents/math_agents/pytorch_expert.md`

### Model Selection

**When to use `inherit`:**
- Most agents (90%+)
- Lets user/orchestrator control model centrally
- Cost-effective
- Simpler configuration

**When to specify model:**
- Agent needs specific capabilities (e.g., very long context)
- Performance critical (speed vs quality trade-off)
- Cost optimization (use cheaper model for simple tasks)
- API diversity (different providers for backup)

**Examples:**
- `math-gpt`: `gpt-5.2` (specialized for complex proofs)
- `math-gemini`: `gemini-3-flash` (fast verification)
- `code-reviewer`: `inherit` (standard review task)

### Tool Selection

**Common tool combinations:**

**Specialist (typical):**
```yaml
tools: Read, Write, Grep, Glob
```

**Specialist with execution:**
```yaml
tools: Read, Write, Bash, Grep, Glob
```

**Reviewer (typical):**
```yaml
tools: Read, Write, Grep, Bash
```

**Team Lead (typical):**
```yaml
tools: Read, Write, Grep, Glob, Bash
```

**Guideline:** Give minimum tools needed. Can always add more later.

### Documentation Quality

**Good agent documentation:**
- Clear examples for every section
- Domain-specific guidance
- Common scenarios with solutions
- Specific quality standards
- Templates and checklists

**Poor agent documentation:**
- Generic platitudes
- "Use your best judgment" repeatedly
- No examples
- Vague standards
- Missing workflows

### Testing New Agents

**After creating an agent:**

1. **Validate frontmatter:**
   ```bash
   # Check YAML is valid
   head -15 system/agents/[team]_agents/[agent].md
   ```

2. **Make discoverable:**
   ```bash
   ./scripts/symlink_agents.sh .claude/agents
   ```

3. **Verify discovery:**
   ```bash
   ls -lh .claude/agents/[agent-name].md
   # Should show symlink to system/agents/...
   ```

4. **Test activation:**
   - Start Claude Code
   - List available agents
   - Activate your new agent
   - Give it a simple test task

5. **Iterate:**
   - Run real task
   - Observe behavior
   - Refine instructions
   - Update conventions if needed

---

## Common Issues & Solutions

### Issue: Agent not appearing in platform

**Cause:** Not symlinked or named incorrectly

**Solution:**
```bash
# Re-run symlink script
./scripts/symlink_agents.sh .claude/agents

# Check for typos in filename
ls system/agents/[team]_agents/

# Verify frontmatter name matches filename convention
```

### Issue: Agent confused about role

**Cause:** Unclear instructions or conflicting guidance

**Solution:**
- Make "Core Responsibility" section very specific
- Remove ambiguous language
- Add concrete examples
- Reference existing working agents for tone

### Issue: Agent ignoring conventions

**Cause:** Convention file not accessible or not emphasized

**Solution:**
- Verify convention file symlinked
- Emphasize in multiple sections: "MUST follow [file]"
- Add convention checks to quality checklist
- Have reviewer enforce strictly

### Issue: Agent asking for guidance constantly

**Cause:** Too little context in instructions

**Solution:**
- Expand workflow section with decision trees
- Add "Common Scenarios" with solutions
- Provide more examples
- Reduce ambiguity in task assignments

---

## Checklist: Adding New Agent

Use this checklist when adding an agent:

```markdown
## New Agent Checklist

### Creation
- [ ] Copied appropriate template
- [ ] Replaced all [placeholders]
- [ ] Customized frontmatter (name, description, tools, model, goal, role)
- [ ] Deleted instruction block
- [ ] Customized domain-specific sections
- [ ] Added quality standards
- [ ] Added workflow examples
- [ ] Saved to correct location: system/agents/[team]_agents/[name].md

### Integration
- [ ] Updated team lead's team structure section
- [ ] Added to symlink script if new convention file
- [ ] Ran symlink script: ./scripts/symlink_agents.sh .claude/agents
- [ ] Verified symlink created: ls .claude/agents/[name].md

### Documentation
- [ ] Added agent to README.md agent list (if not auto-generated)
- [ ] Updated team documentation if new team
- [ ] Created/updated convention file if needed

### Testing
- [ ] Verified frontmatter YAML is valid
- [ ] Agent appears in platform agent list
- [ ] Can activate agent successfully
- [ ] Gave test task - agent performed correctly
- [ ] Agent followed conventions
- [ ] Agent communicated properly

### Refinement
- [ ] Incorporated feedback from test run
- [ ] Updated instructions based on issues
- [ ] Clarified any confusing sections
- [ ] Ready for production use
```

---

## Examples

See existing agents for reference:

**Good specialist examples:**
- `system/agents/math_agents/math_gpt.md` - Clear technical focus
- `system/agents/coding_agents/ai_engineer.md` - Detailed workflow
- `system/agents/design_agents/latex_specialist.md` - Domain-specific standards

**Good reviewer examples:**
- `system/agents/math_agents/math_team_reviewer.md` - Comprehensive checks
- `system/agents/coding_agents/code_reviewer.md` - Clear quality criteria

**Good team lead examples:**
- `system/agents/math_agents/math_lead.md` - Complete coordination workflow
- `system/agents/coding_agents/ai_architect.md` - Strategic planning focus

---

## Questions?

**Where to get help:**
- Check existing agents in `system/agents/`
- Review templates in `system/templates/`
- Read this guide thoroughly
- Test with simple tasks first
- Iterate based on results

**Common questions:**

**Q: Can one agent be in multiple teams?**
A: No - each agent belongs to one team. Create separate agents if needed.

**Q: Can I modify existing agents?**
A: Yes - edit files in `system/agents/` then re-run symlink script.

**Q: Do I need a new team lead for every team?**
A: Yes - each team needs its own lead for coordination.

**Q: Can specialists communicate directly?**
A: Yes - via team discussion files. But team lead should coordinate.

**Q: How many specialists can a team have?**
A: No hard limit. Math team has 6, Coding has 8. Keep it manageable.

---

**Happy agent creating! 🤖**
