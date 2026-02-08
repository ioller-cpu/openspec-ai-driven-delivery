# OpenSpec AI-Driven Delivery

Custom OpenSpec schema and skill overlays that add AI-powered code intelligence to the spec-driven workflow.

## What this adds

| Protocol | Where | What it does |
|---|---|---|
| **Requirement Source (RS)** | Skill overlays: `new`, `ff` | Detects Jira keys in input, fetches full details, creates `requirements-source.md` |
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
  schema.yaml              # ai-driven-delivery schema (CI + DI in instructions)
  templates/               # Artifact templates (proposal, spec, design, tasks)
overlays/
  commands/opsx/
    new.md                 # vanilla + RS protocol
    ff.md                  # vanilla + RS protocol
    verify.md              # vanilla + AC protocol
  skills/
    openspec-new-change/   # mirror of new.md
    openspec-ff-change/    # mirror of ff.md
    openspec-verify-change/# mirror of verify.md
config.template.yaml       # Generic config template for new projects
install.sh                 # First-time setup
upgrade.sh                 # Re-apply after OpenSpec update
```

## Design decisions

- **Schema for CI + DI**: These are guidance text that the vanilla skills read via `openspec instructions`. Survives `openspec update`.
- **Overlays for RS + AC**: These require workflow changes (detecting Jira keys, adding verification dimensions) that can't be expressed as schema instructions.
- **6 overlay files** instead of 20: Only `new`, `ff`, `verify` need modification. `apply`, `continue`, `archive`, etc. stay vanilla.
