---
name: openspec-ff-change
description: Fast-forward through OpenSpec artifact creation. Use when the user wants to quickly create all artifacts needed for implementation without stepping through each one individually.
license: MIT
compatibility: Requires openspec CLI.
metadata:
  author: openspec
  version: "1.0"
  generatedBy: "ai-driven-delivery"
---

Fast-forward through artifact creation - generate everything needed to start implementation.

**Input**: The argument after `/opsx:ff` is the change name (kebab-case), OR a description of what the user wants to build.

**Steps**

1. **Get input and detect requirement source**

   **1a. Get user input**

   If no input provided, use the **AskUserQuestion tool** (open-ended, no preset options) to ask:
   > "What change do you want to work on? Describe what you want to build or fix. You can also provide issue tracker keys (e.g., PROJ-123) or a query filter."

   **1b. Detect requirement source references**

   Analyze the input for issue tracker references:
   - Issue tracker keys matching pattern `[A-Z][A-Z0-9]+-\d+` (e.g., PROJ-123, PROJ-123,PROJ-456)
   - Query expressions containing operators (`=`, `AND`, `IN`, `OR`, `ORDER BY`, etc.)
   - If neither detected: treat as plain description (skip to 1d)

   **1c. Fetch and enrich (if references detected AND requirement source tools available)**

   If requirement source tools are available (see **Requirement Source Protocol** below):
   - Fetch full details of referenced items (descriptions, acceptance criteria, sub-items)
   - For items with sub-items, fetch sub-item details too (one extra batch)
   - Store enriched data in memory for now (will be written as `requirements-source.md` after step 2 creates the change directory)
   - Show brief summary: `RS: Fetched N items, M acceptance criteria, K sub-items`
   - If fetch fails: warn and continue with whatever was retrieved

   If no requirement source tools are available, skip this step.

   **1d. Derive change name**

   - If from requirement source: derive from the main item's title/summary
   - If from plain description: derive a kebab-case name (e.g., "add user authentication" → `add-user-auth`)

   **IMPORTANT**: Do NOT proceed without understanding what the user wants to build.

2. **Create the change directory**
   ```bash
   openspec new change "<name>"
   ```
   This creates a scaffolded change at `openspec/changes/<name>/`.

   If requirement source data was fetched in step 1c, write `requirements-source.md` to the change directory now.

3. **Get the artifact build order**
   ```bash
   openspec status --change "<name>" --json
   ```
   Parse the JSON to get:
   - `applyRequires`: array of artifact IDs needed before implementation (e.g., `["tasks"]`)
   - `artifacts`: list of all artifacts with their status and dependencies

4. **Create artifacts in sequence until apply-ready**

   Use the **TodoWrite tool** to track progress through the artifacts.

   Loop through artifacts in dependency order (artifacts with no pending dependencies first):

   a. **For each artifact that is `ready` (dependencies satisfied)**:
      - Get instructions:
        ```bash
        openspec instructions <artifact-id> --change "<name>" --json
        ```
      - The instructions JSON includes:
        - `context`: Project background (constraints for you - do NOT include in output)
        - `rules`: Artifact-specific rules (constraints for you - do NOT include in output)
        - `template`: The structure to use for your output file
        - `instruction`: Schema-specific guidance for this artifact type
        - `outputPath`: Where to write the artifact
        - `dependencies`: Completed artifacts to read for context
      - Read any completed dependency files for context
      - Create the artifact file using `template` as the structure
      - Apply `context` and `rules` as constraints - but do NOT copy them into the file
      - Show brief progress: "✓ Created <artifact-id>"

   b. **Continue until all `applyRequires` artifacts are complete**
      - After creating each artifact, re-run `openspec status --change "<name>" --json`
      - Check if every artifact ID in `applyRequires` has `status: "done"` in the artifacts array
      - Stop when all `applyRequires` artifacts are done

   c. **If an artifact requires user input** (unclear context):
      - Use **AskUserQuestion tool** to clarify
      - Then continue with creation

5. **Show final status**
   ```bash
   openspec status --change "<name>"
   ```

**Output**

After completing all artifacts, summarize:
- Change name and location
- List of artifacts created with brief descriptions
- What's ready: "All artifacts created! Ready for implementation."
- Prompt: "Run `/opsx:apply` to start implementing."

**Artifact Creation Guidelines**

- Follow the `instruction` field from `openspec instructions` for each artifact type
- The schema defines what each artifact should contain - follow it
- Read dependency artifacts for context before creating new ones
- Use the `template` as a starting point, filling in based on context

**Guardrails**
- Create ALL artifacts needed for implementation (as defined by schema's `apply.requires`)
- Always read dependency artifacts before creating a new one
- If context is critically unclear, ask the user - but prefer making reasonable decisions to keep momentum
- If a change with that name already exists, ask if user wants to continue it or create a new one
- Verify each artifact file exists after writing before proceeding to next
- If requirement source tools are available and input contains issue tracker references, fetch and enrich before proceeding — but degrade gracefully if fetch fails

---

**Requirement Source Protocol**

This protocol enriches the change input with structured data from external requirement sources (issue trackers, project management tools). It is entirely optional — if no requirement source tools are available or the user provides a plain description, skip this protocol entirely.

**Goal**: Fetch complete requirement details (descriptions, acceptance criteria, sub-items) and store them in a structured format that artifact creation can leverage.

**Detection**:

Analyze user input for requirement source references:

| Input pattern | Type | Action |
|---|---|---|
| Keys matching `[A-Z][A-Z0-9]+-\d+` (e.g., PROJ-123) | Single/multiple items | Fetch details directly |
| Comma/space-separated keys | Multiple items | Batch fetch details |
| Expression with operators (`=`, `AND`, `IN`, `OR`, `ORDER BY`, etc.) | Query filter | Search first, then fetch results |
| Plain description without references | No requirement source | Skip protocol, use as-is |

If ambiguous, ask the user if they want to provide specific references or proceed with the description.

**Fetch strategy**:

1. **Single item**: Get full detail
2. **Multiple items**: Batch fetch (respect provider limits)
3. **Query/filter**: Search → collect result keys → batch fetch details
4. **Sub-items**: After fetching parent items, check for sub-items. If present, fetch their details too (one additional batch)

**What to extract from each item**:
- Title/summary
- Full description
- **Acceptance criteria** (critical — these feed directly into spec completion criteria)
- **Sub-items** list with their own titles, descriptions, and acceptance criteria
- Priority and type (for ordering)
- Labels (for grouping into capabilities)
- Parent reference (for context/hierarchy)

**Storage format**:

Store as `requirements-source.md` in the change directory:

```markdown
# Requirements Source

## Origin
- Source: {provider name}
- References: {list of keys}
- Total items: {count}
- Total acceptance criteria: {count}
- Total sub-items: {count}

## Consolidated Summary
{1-2 paragraph summary of all items combined}

## Requirement Items

### {KEY-1}: {Title}
- Type: {type} | Priority: {priority} | Status: {status}
- **Description**: {full description}
- **Acceptance Criteria**:
  - {criterion 1}
  - {criterion 2}
- **Sub-items**:
  - {SUB-KEY-1}: {title} ({type}, {status})
    - Acceptance Criteria: {if available}
  - {SUB-KEY-2}: {title} ({type}, {status})

### {KEY-2}: {Title}
...

## Suggested Capability Mapping
Based on the requirement items, suggested grouping for OpenSpec specs:
- {Capability 1}: covers {KEY-1}, {KEY-2} — {brief rationale}
- {Capability 2}: covers {KEY-3} — {brief rationale}
```

**Display format**:

When requirement source is active, show brief notes:

```
Using change: preferences-system
  RS: Fetched 3 items from issue tracker (PROJ-123, PROJ-456, PROJ-789)
  RS: 12 acceptance criteria, 5 sub-items
  RS: Stored requirements-source.md
```

**What NOT to do**:
- Do NOT fetch more than 50 items per query (respect provider batch limits)
- Do NOT recursively fetch sub-items beyond one level (parent → children only)
- Do NOT block on fetch failures — if a fetch fails, log the error and continue with whatever was retrieved
- Do NOT skip artifact creation if fetch partially fails — use whatever data is available

---

**Appendix: Known Requirement Source Providers**

This appendix maps the generic operations in the Requirement Source Protocol to specific tool calls.

**Provider: Jira (via MCP)**

Tools are identified by the `jira_` prefix in MCP tool names.

| Protocol operation | Tool call | Returns |
|---|---|---|
| Search by query/filter | `jira_search_by_jql(jql="{query}")` | List of matching issue keys with summary, type, status |
| Get single item detail | `jira_get_issue_detail(issueKey="{key}")` | Full detail: description, acceptance criteria, subtasks, priority, labels |
| Get multiple items detail | `jira_get_issues_batch(issueKeys="{key1},{key2},...")` | Same as above, for up to 50 items |
| Get available item types | `jira_get_project_issue_types(projectKey="{project}")` | List of issue types (Story, Bug, Task, etc.) |

**Typical flow for issue keys**:
1. `jira_get_issues_batch(issueKeys)` → get full details
2. For each item with subtasks, collect subtask keys
3. `jira_get_issues_batch(subtaskKeys)` → get subtask details
4. Combine into requirements-source.md

**Typical flow for query/filter (JQL)**:
1. `jira_search_by_jql(jql)` → get matching keys
2. `jira_get_issues_batch(matchingKeys)` → get full details
3. For each item with subtasks, collect and fetch subtask details
4. Combine into requirements-source.md

**Issue key detection**: Pattern `[A-Z][A-Z0-9]+-\d+`

**Query detection**: Input contains query operators (`=`, `!=`, `~`, `IN`, `NOT IN`, `AND`, `OR`, `ORDER BY`) combined with field names (`project`, `status`, `assignee`, `fixVersion`, `sprint`, `labels`, `issuetype`, `priority`)

**When this provider is unavailable**:
If no tools with the `jira_` prefix are available, the Requirement Source Protocol is skipped entirely.
