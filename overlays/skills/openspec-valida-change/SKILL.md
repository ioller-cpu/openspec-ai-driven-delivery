---
name: openspec-valida-change
description: Validate a Jira issue against the team task-quality template before planning. Use when the user wants to check that a Jira ticket is well-formed (clear scope, acceptance criteria, labels) before running /opsx:ff or /opsx:new. Advisory only — never blocks.
license: MIT
compatibility: Requires the jira_ MCP tools and openspec/protocols/jira-task-template.md.
metadata:
  author: openspec
  version: "1.0"
  generatedBy: "ai-driven-delivery"
---

Validate a Jira issue against the team's task-quality template **before** planning. Run this ahead of `/opsx:ff` or `/opsx:new` to check that the ticket is well-formed. This skill is **advisory** — it never blocks; you always decide whether to continue.

**Input**: One or more Jira issue keys (pattern `[A-Z][A-Z0-9]+-\d+`, e.g. `PROJ-123` or `PROJ-123,PROJ-456`).

**Steps**

1. **Get the Jira key(s)**

   - If no input provided, use the **AskUserQuestion tool** (open-ended, no preset options) to ask:
     > "¿Qué tarea de Jira quieres validar? Indica la clave (p. ej. PROJ-123)."
   - Validate that the input matches `[A-Z][A-Z0-9]+-\d+`. If it does not look like a Jira key, tell the user this command needs a Jira issue key and stop.

2. **Check Jira tools are available**

   - This skill requires MCP tools with the `jira_` prefix (see **Jira Provider** appendix below).
   - If no `jira_` tools are available, report that validation can't run without the Jira integration and stop.

3. **Fetch the issue(s)**

   - Single key: `jira_get_issue_detail(issueKey="{key}")`
   - Multiple keys: `jira_get_issues_batch(issueKeys="{key1},{key2},...")`
   - For each item with sub-items, fetch their details too (one extra batch) so the validation sees the full picture.
   - Extract for each item: summary, full description (contexto, alcance funcional, componentes/capacidades, restricciones, referencias), **acceptance criteria**, labels, type, priority, and sub-items.
   - If the fetch fails: report the error and stop — you cannot validate what you cannot read.

4. **Load the validation template**

   - Read `openspec/protocols/jira-task-template.md` (relative to the project root). This is the **single source of truth** for what a well-formed task looks like; it is installed by the ai-driven-delivery framework and meant to be replaced wholesale when the standard changes.
   - If the file is missing, warn that the validation template is not installed in this project (`openspec/protocols/jira-task-template.md`) and ask the user — via **AskUserQuestion** — whether to skip validation and continue, or stop to install it.

5. **Validate holistically**

   Compare the fetched issue against the template's intent. This is a **holistic judgment**, not a mechanical line-by-line or regex match — the template defines what a good task communicates, not an exact format. Assess, weighting by the template's priority matrix (acceptance criteria are critical):

   - **Acceptance criteria** (priority 1): expressed in CUANDO/ENTONCES form, **at least 4 scenarios**, each with an observable expected result. This is the most important dimension.
   - **Description — Contexto + Alcance funcional** (priority 2): the problem, why now, what exists today, and the functional scope (user flows, business entities, external integrations at a "depends on X" level).
   - **Description — Componentes / capacidades a entregar** (priority 3): a high-level functional list of observable capabilities.
   - **Summary** (priority 4): `[verbo en infinitivo] + [capability] + [contexto breve]`, clear enough to derive a kebab-case change name.
   - **Labels** (priority 5): routing labels present where applicable (`repo:`, `repo-sec:`, `cap:`, `layer:`).
   - **Minimal-technical-context principle**: the task describes *what* should happen functionally — flag it if the ticket prescribes architecture, layers, patterns, or libraries in the body instead of leaving that to team conventions.

6. **Report the result**

   - **PASS** — `✅ {KEY} cumple la plantilla`. Add a one-line note on its strengths. Suggest the next step: "Puedes continuar con `/opsx:ff {KEY}` o `/opsx:new`."
   - **PARTIAL / FAIL** — `⚠️ {KEY} no cumple del todo la plantilla`. List the specific unmet expectations **grouped by priority**, each with a concrete, actionable suggestion (e.g. "Solo hay 2 criterios de aceptación; la plantilla exige ≥4 — faltan al menos un caso de error y una validación de entrada").
   - **In all non-pass cases**, end with the **AskUserQuestion tool**:
     > "La tarea no cumple del todo la plantilla. ¿Deseas continuar de todas formas?"
     - Continuar → confirm the user may proceed to planning (`/opsx:ff` / `/opsx:new`).
     - Parar → end so the user can refine the ticket first.

**Output**

A concise validation report for each key: PASS/PARTIAL/FAIL, the unmet expectations (if any) grouped by priority with suggestions, and the next-step prompt.

**Guardrails**
- **Read-only**: never modify the Jira issue, and never create or touch any OpenSpec change. This skill only reads and reports.
- **Advisory, never blocking**: validation results never abort the workflow on their own — the user always decides whether to continue.
- **Holistic over mechanical**: judge intent against the template; do not fail a task over cosmetic formatting differences.
- **Degrade gracefully**: if the template file or the Jira data is unavailable, explain why and let the user decide, rather than failing silently.

---

**Appendix: Jira Provider (via MCP)**

Tools are identified by the `jira_` prefix in MCP tool names.

| Operation | Tool call | Returns |
|---|---|---|
| Get single item detail | `jira_get_issue_detail(issueKey="{key}")` | Full detail: description, acceptance criteria, subtasks, priority, labels |
| Get multiple items detail | `jira_get_issues_batch(issueKeys="{key1},{key2},...")` | Same as above, for up to 50 items |

**Issue key detection**: Pattern `[A-Z][A-Z0-9]+-\d+`

**When this provider is unavailable**: if no tools with the `jira_` prefix are available, this skill cannot run — report it and stop.
