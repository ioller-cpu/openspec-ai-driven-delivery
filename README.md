# OpenSpec AI-Driven Delivery

Version: **1.1.0** (see `VERSION`)

Custom OpenSpec schema and skill overlays that add AI-powered code intelligence to the spec-driven workflow.

## What this adds

| Protocol | Where | What it does |
|---|---|---|
| **Requirement Source (RS)** | Skill overlays: `new`, `ff` | Detects Jira keys in input, fetches full details, creates `requirements-source.md` |
| **Jira Validation (JV)** | Command + skill: `valida` | Validates a Jira issue against the team task-quality template (`openspec/protocols/jira-task-template.md`) before planning. Advisory — never blocks. |
| **Design Intelligence (DI)** | Schema: `design.instruction` | Queries code intelligence for architectural patterns before creating design artifact |
| **Code Intelligence (CI)** | Schema: `apply.instruction` | Per-task MCP queries (1-3/task) before implementing each task |
| **Architectural Compliance (AC)** | Skill overlay: `verify` | Validates implementation against MCP architectural guidelines |

## Install in a new project

```bash
git clone <this-repo> /tmp/add
cd /your/project
/tmp/add/install.sh .
# Edit openspec/config.yaml with your project details
rm -rf /tmp/add
```

## Upgrade when OpenSpec releases a new version

```bash
npm install -g @fission-ai/openspec@latest
/path/to/this-repo/upgrade.sh /your/project
```

## Structure

```
schema/
  schema.yaml               # ai-driven-delivery schema (CI + DI in instructions)
  templates/                # Artifact templates (proposal, spec, design, tasks)
overlays/
  commands/opsx/
    new.md                  # vanilla + RS protocol
    ff.md                   # vanilla + RS protocol
    valida.md               # NEW command — JV protocol (Jira validation)
    verify.md               # vanilla + AC protocol
  skills/
    openspec-new-change/    # mirror of new.md
    openspec-ff-change/     # mirror of ff.md
    openspec-valida-change/ # mirror of valida.md
    openspec-verify-change/ # mirror of verify.md
protocols/
  jira-task-template.md     # JV: single task-quality template (replace to change the standard)
config.template.yaml        # Generic config template for new projects
VERSION                     # Framework version (SemVer)
install.sh                  # First-time setup
upgrade.sh                  # Re-apply after OpenSpec update
```

Installed into target projects, the JV template lands at `openspec/protocols/jira-task-template.md`.

## Design decisions

- **Schema for CI + DI**: These are guidance text that the vanilla skills read via `openspec instructions`. Survives `openspec update`.
- **Overlays for RS + AC**: These require workflow changes (detecting Jira keys, adding verification dimensions) that can't be expressed as schema instructions.
- **`valida` is a standalone command**, not a gate inside `ff`/`new`: keeps the heavy planning commands clean and lets validation run independently before planning. As a non-vanilla command name it survives `openspec update --force` and is re-applied by `upgrade.sh`.
- **Single, replaceable JV template**: one `protocols/jira-task-template.md` is the source of truth, propagated to every project by `install.sh`/`upgrade.sh`. Swap the file (and bump `VERSION`) to change the standard for all tenants at once.
- **8 overlay files** instead of 20: Only `new`, `ff`, `valida`, `verify` need command/skill files. `apply`, `continue`, `archive`, etc. stay vanilla.
