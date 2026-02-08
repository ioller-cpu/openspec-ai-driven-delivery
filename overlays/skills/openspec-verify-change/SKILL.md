---
name: openspec-verify-change
description: Verify implementation matches change artifacts. Use when the user wants to validate that implementation is complete, correct, and coherent before archiving.
license: MIT
compatibility: Requires openspec CLI.
metadata:
  author: openspec
  version: "1.0"
  generatedBy: "ai-driven-delivery"
---

Verify that an implementation matches the change artifacts (specs, tasks, design).

**Input**: Optionally specify a change name after `/opsx:verify` (e.g., `/opsx:verify add-auth`). If omitted, check if it can be inferred from conversation context. If vague or ambiguous you MUST prompt for available changes.

**Steps**

1. **If no change name provided, prompt for selection**

   Run `openspec list --json` to get available changes. Use the **AskUserQuestion tool** to let the user select.

   Show changes that have implementation tasks (tasks artifact exists).
   Include the schema used for each change if available.
   Mark changes with incomplete tasks as "(In Progress)".

   **IMPORTANT**: Do NOT guess or auto-select a change. Always let the user choose.

2. **Check status to understand the schema**
   ```bash
   openspec status --change "<name>" --json
   ```
   Parse the JSON to understand:
   - `schemaName`: The workflow being used (e.g., "spec-driven")
   - Which artifacts exist for this change

3. **Get the change directory and load artifacts**

   ```bash
   openspec instructions apply --change "<name>" --json
   ```

   This returns the change directory and context files. Read all available artifacts from `contextFiles`.

4. **Initialize verification report structure**

   Create a report structure with four dimensions:
   - **Completeness**: Track tasks and spec coverage
   - **Correctness**: Track requirement implementation and scenario coverage
   - **Coherence**: Track design adherence and pattern consistency
   - **Architectural Compliance**: Track adherence to project architectural guidelines (requires code intelligence tools)

   Each dimension can have CRITICAL, WARNING, or SUGGESTION issues.

5. **Verify Completeness**

   **Task Completion**:
   - If tasks.md exists in contextFiles, read it
   - Parse checkboxes: `- [ ]` (incomplete) vs `- [x]` (complete)
   - Count complete vs total tasks
   - If incomplete tasks exist:
     - Add CRITICAL issue for each incomplete task
     - Recommendation: "Complete task: <description>" or "Mark as done if already implemented"

   **Spec Coverage**:
   - If delta specs exist in `openspec/changes/<name>/specs/`:
     - Extract all requirements (marked with "### Requirement:")
     - For each requirement:
       - Search codebase for keywords related to the requirement
       - Assess if implementation likely exists
     - If requirements appear unimplemented:
       - Add CRITICAL issue: "Requirement not found: <requirement name>"
       - Recommendation: "Implement requirement X: <description>"

6. **Verify Correctness**

   **Requirement Implementation Mapping**:
   - For each requirement from delta specs:
     - Search codebase for implementation evidence
     - If found, note file paths and line ranges
     - Assess if implementation matches requirement intent
     - If divergence detected:
       - Add WARNING: "Implementation may diverge from spec: <details>"
       - Recommendation: "Review <file>:<lines> against requirement X"

   **Scenario Coverage**:
   - For each scenario in delta specs (marked with "#### Scenario:"):
     - Check if conditions are handled in code
     - Check if tests exist covering the scenario
     - If scenario appears uncovered:
       - Add WARNING: "Scenario not covered: <scenario name>"
       - Recommendation: "Add test or implementation for scenario: <description>"

7. **Verify Coherence**

   **Design Adherence**:
   - If design.md exists in contextFiles:
     - Extract key decisions (look for sections like "Decision:", "Approach:", "Architecture:")
     - Verify implementation follows those decisions
     - If contradiction detected:
       - Add WARNING: "Design decision not followed: <decision>"
       - Recommendation: "Update implementation or revise design.md to match reality"
   - If no design.md: Skip design adherence check, note "No design.md to verify against"

   **Code Pattern Consistency**:
   - Review new code for consistency with project patterns
   - Check file naming, directory structure, coding style
   - If significant deviations found:
     - Add SUGGESTION: "Code pattern deviation: <details>"
     - Recommendation: "Consider following project pattern: <example>"

8. **Verify Architectural Compliance** (requires code intelligence)

   If code intelligence tools (tools with `mcp__` prefix) are available, run the **Architectural Compliance Protocol** below. If no code intelligence tools are detected, skip this step and note "Architectural compliance: Skipped (no code intelligence tools available)" in the report.

   **Context Discovery**:
   - Detect the project ecosystem from `openspec/config.yaml` (same method as the Design Intelligence Protocol)
   - Analyze the implemented code files (from change tasks) to identify capabilities:

     | Code evidence | Capability detected |
     |---|---|
     | REST controllers, route handlers, API annotations | `rest-api` |
     | Message listeners, producers, stream bindings | `messaging` |
     | Repository classes, entity annotations, migrations | `persistence` |
     | Security filters, auth annotations, token handling | `security` |
     | Scheduled tasks, cron expressions, job classes | `scheduling` |
     | Test files, test configurations | `testing` |

   - Query code intelligence to discover which guidelines apply to the detected capabilities
   - Always include base guidelines: quality, architecture-style

   **Validation Table Extraction**:
   - For each applicable guideline, extract its validation table (lightweight rules with ID, criteria, type, verification method)
   - Group validations by type for execution

   **Validation Execution**:
   - Execute each validation against the implemented code:

     | Validation type | How to verify |
     |---|---|
     | FILE_EXISTS | Check if the specified file path exists in the project |
     | PATTERN_PRESENT | Search for the regex pattern in the specified scope |
     | PATTERN_ABSENT | Verify the regex pattern does NOT appear in the specified scope |
     | COMMAND_EXEC | Run the command and check exit code or output against expected value |
     | COVERAGE_CHECK | Run test coverage and verify it meets the minimum threshold |
     | COUNT_MIN | Count occurrences of a pattern and verify it meets the minimum |
     | PATTERN_CHECK | Check that code follows a structural pattern (naming, location, etc.) |

   - For each validation that fails, determine severity:
     - Validations from architectural guidelines (priority >= 90): CRITICAL
     - Validations from quality/testing guidelines (priority 70-89): WARNING
     - Validations from style/convention guidelines (priority < 70): SUGGESTION
   - Record: validation ID, context name, criteria description, expected vs actual, file references
   - For each validation that passes: record as passed (for the summary count)

   **Results Collection**:
   - Group results by context/guideline
   - Calculate pass rate per context and overall
   - Add failed validations to the report as issues at the determined severity level

9. **Generate Verification Report**

   **Summary Scorecard**:
   ```
   ## Verification Report: <change-name>

   ### Summary
   | Dimension                | Status                      |
   |--------------------------|------------------------------|
   | Completeness             | X/Y tasks, N reqs           |
   | Correctness              | M/N reqs covered            |
   | Coherence                | Followed/Issues             |
   | Architectural Compliance | P/Q validations passed (R%) |
   ```

   If architectural compliance was skipped (no code intelligence), show "Skipped (no CI tools)" instead of pass/fail counts.

   **Issues by Priority**:

   1. **CRITICAL** (Must fix before archive):
      - Incomplete tasks
      - Missing requirement implementations
      - Architectural violations from mandatory guidelines (priority >= 90)
      - Each with specific, actionable recommendation

   2. **WARNING** (Should fix):
      - Spec/design divergences
      - Missing scenario coverage
      - Quality/testing guideline violations
      - Each with specific recommendation

   3. **SUGGESTION** (Nice to fix):
      - Pattern inconsistencies
      - Minor improvements
      - Style/convention guideline deviations
      - Each with specific recommendation

   **Architectural Compliance Detail** (only if step 8 ran):
   ```
   ### Architectural Compliance

   **Contexts evaluated**: <list of guideline names>
   **Overall**: P/Q validations passed (R%)

   | Context | Passed | Failed | Pass Rate |
   |---------|--------|--------|-----------|
   | <name>  | N      | M      | X%        |

   **Violations**:
   - [CRITICAL] <context>/<validation-id>: <criteria> — Expected: <expected>, Found: <actual> — File: <path>
   - [WARNING] <context>/<validation-id>: <criteria> — <details>
   ```

   **Final Assessment**:
   - If CRITICAL issues: "X critical issue(s) found. Fix before archiving."
   - If only warnings: "No critical issues. Y warning(s) to consider. Ready for archive (with noted improvements)."
   - If all clear: "All checks passed. Ready for archive."

**Verification Heuristics**

- **Completeness**: Focus on objective checklist items (checkboxes, requirements list)
- **Correctness**: Use keyword search, file path analysis, reasonable inference - don't require perfect certainty
- **Coherence**: Look for glaring inconsistencies, don't nitpick style
- **Architectural Compliance**: Trust MCP validation tables — they are the source of truth for architectural rules
- **False Positives**: When uncertain, prefer SUGGESTION over WARNING, WARNING over CRITICAL
- **Actionability**: Every issue must have a specific recommendation with file/line references where applicable

**Graceful Degradation**

- If only tasks.md exists: verify task completion only, skip spec/design/architectural checks
- If tasks + specs exist: verify completeness and correctness, skip design and architectural
- If full artifacts: verify all four dimensions (three always, architectural if code intelligence available)
- If no code intelligence tools: skip architectural compliance, note in report
- Always note which checks were skipped and why

**Output Format**

Use clear markdown with:
- Table for summary scorecard
- Grouped lists for issues (CRITICAL/WARNING/SUGGESTION)
- Code references in format: `file.ts:123`
- Specific, actionable recommendations
- No vague suggestions like "consider reviewing"

---

**Architectural Compliance Protocol**

This protocol verifies that implemented code follows the project's architectural guidelines as defined in the code intelligence system. It is entirely optional — if no code intelligence tools (`mcp__*`) are available, skip this protocol and report architectural compliance as "Skipped."

**Goal**: Discover which architectural guidelines apply to the implemented code, extract their validation tables, execute the validations, and report violations grouped by severity.

**Ecosystem detection**:

Detect the project ecosystem once:
1. Read `openspec/config.yaml` — look for `context.tech_stack` or `context.mcp_integration`
2. Map the tech stack to an ecosystem identifier (the primary framework/platform name)
3. If unclear, ask the user: "What ecosystem should I use for code intelligence queries?"
4. Store as `{ecosystem}` for all queries below

| Config tech_stack contains | Ecosystem parameter |
|---|---|
| Spring, Spring Boot | `spring` |
| React | `react` |
| Vue | `vue` |
| Angular | `angular` |
| Django | `django` |
| FastAPI | `fastapi` |
| Flask | `flask` |
| NestJS | `nestjs` |
| Express | `express` |
| Rails | `rails` |
| Laravel | `laravel` |

If the tech stack contains multiple frameworks, use the primary one that defines the project structure.

**Context discovery strategy**:

1. **Analyze implemented code** — scan the files modified/created by the change's tasks to detect capabilities:

   | Code evidence | Capability detected |
   |---|---|
   | REST controllers, route handlers, API annotations | `rest-api` |
   | Message listeners, producers, stream bindings | `messaging` |
   | Repository classes, entity annotations, migrations | `persistence` |
   | Security filters, auth annotations, token handling | `security` |
   | Scheduled tasks, cron expressions, job classes | `scheduling` |
   | Test files, test configurations | `testing` |

2. **Discover applicable contexts** — query code intelligence for guidelines matching detected capabilities. Always include base contexts (quality, architecture-style).

3. **Filter to relevant contexts** — only extract validations from contexts that actually apply to the implemented code. Do not validate against every context in the system.

**Validation extraction**:

For each applicable context, extract the validation table. Each validation has:
- **ID**: Unique identifier within the context (format: PREFIX-NN)
- **Criterio**: What is being validated (human-readable description)
- **Tipo**: Validation type (FILE_EXISTS, PATTERN_PRESENT, PATTERN_ABSENT, COMMAND_EXEC, COVERAGE_CHECK, COUNT_MIN, PATTERN_CHECK)
- **Verificacion**: How to verify (specific file path, regex pattern, command, or threshold)

**Validation execution by type**:

| Type | Execution method | Pass condition |
|---|---|---|
| FILE_EXISTS | Check if file path exists | File exists at specified path |
| PATTERN_PRESENT | Search for regex in specified scope | At least one match found |
| PATTERN_ABSENT | Search for regex in specified scope | Zero matches found |
| COMMAND_EXEC | Run command, capture output | Exit code 0 AND output matches expected (if specified) |
| COVERAGE_CHECK | Run coverage tool, parse result | Coverage percentage >= specified threshold |
| COUNT_MIN | Count regex matches in scope | Count >= specified minimum |
| PATTERN_CHECK | Check structural pattern (naming, file location) | Pattern matches project conventions |

**Severity mapping**:

| Source guideline priority | Validation failure severity |
|---|---|
| >= 90 (architectural) | CRITICAL |
| 70-89 (quality/testing) | WARNING |
| < 70 (conventions/style) | SUGGESTION |

**What NOT to do**:
- Do NOT auto-correct violations — verify reports, it does not fix
- Do NOT load every context in the system — only those relevant to the implemented code
- Do NOT use `ctx_get` (heavy) when `ctx_get_validations` (lightweight) provides the validation tables
- Do NOT block the report if some validations cannot be executed — skip them and note as "Could not verify"
- Do NOT fail the entire verification if code intelligence queries fail — report architectural compliance as "Partially evaluated" and continue

**Display format**:

When architectural compliance is being verified, show brief progress:

```
Verifying architectural compliance...
  AC: Detected capabilities: rest-api, persistence, testing
  AC: Applicable contexts: architecture-style, api-first-execution-enforcement, quality
  AC: Extracted 23 validations across 3 contexts
  AC: Executing validations...
  AC: Results: 19/23 passed (83%), 2 CRITICAL, 1 WARNING, 1 SUGGESTION
```

The `AC:` lines are brief (one line each). They show progress through the protocol. If no code intelligence is available, these lines are simply omitted.

---

**Appendix: Known Architectural Compliance Providers**

This appendix maps the generic operations in the Architectural Compliance Protocol to specific tool calls. The protocol itself is provider-agnostic — this appendix enables actual tool invocation.

**Provider: MCP (Model Context Protocol)**

Tools are identified by the `mcp__` prefix. All ecosystem-parameterized tools accept the `{ecosystem}` value detected during ecosystem detection.

| Protocol operation | Tool call | Returns |
|---|---|---|
| List all available contexts | `ctx_list(ecosystem="{ecosystem}")` | All context names, titles, versions, summaries |
| Get context summary (lightweight) | `ctx_summary(ecosystem="{ecosystem}", name="{name}")` | Condensed overview for relevance assessment |
| Get validation tables from context | `ctx_get_validations(ecosystem="{ecosystem}", name="{name}")` | All validation tables, prohibitions, and checklist items in compact JSON |
| Get full context (heavy) | `ctx_get(ecosystem="{ecosystem}", name="{name}")` | Full guideline content — use only if validations need clarification |
| Search for contexts by topic | `ctx_search(ecosystem="{ecosystem}", query="{capability keyword}")` | Matching contexts with content preview |
| Get contexts for a task | `ctx_get_for_task(ecosystem="{ecosystem}", task="{capability description}")` | Recommended contexts for the capability |
| Search code by pattern | `search_semantic(query="{pattern to find}", fileLanguage="{language}")` | Code matches for PATTERN_PRESENT/PATTERN_ABSENT validations |
| Search code by name | `search_by_name(name="{name}", fileLanguage="{language}")` | Exact name matches for FILE_EXISTS-style checks |

**Typical flow**:

1. **Discover contexts**: `ctx_get_for_task(ecosystem, task)` with the change description to find which contexts apply, then add base contexts (quality, architecture-style) if not already included
2. **Extract validations**: `ctx_get_validations(ecosystem, name)` for each applicable context — returns lightweight validation tables
3. **Execute validations**: For each validation, use the appropriate verification method:
   - FILE_EXISTS: Use filesystem check or `Glob`
   - PATTERN_PRESENT/PATTERN_ABSENT: Use `Grep` with the regex pattern
   - COMMAND_EXEC: Run the command via `Bash`
   - COVERAGE_CHECK: Run coverage command via `Bash`, parse output
   - COUNT_MIN: Use `Grep` with count mode
   - PATTERN_CHECK: Use `Glob` or `Grep` for structural verification
4. **Clarify if needed**: `ctx_get(ecosystem, name)` — ONLY if a specific validation rule is unclear

**Context discovery heuristic**:

Rather than loading summaries for every context, use this efficient approach:

1. `ctx_get_for_task(ecosystem, "{change description}")` — gets recommended contexts for the overall change
2. For each detected capability keyword, `ctx_search(ecosystem, "{keyword}")` — finds additional relevant contexts
3. Deduplicate and add base contexts (quality, architecture-style)
4. This typically yields 3-7 applicable contexts, keeping the query count manageable

**When this provider is unavailable**:

If no tools with the `mcp__` prefix are available, the Architectural Compliance Protocol is skipped entirely. The verification report notes "Architectural Compliance: Skipped (no code intelligence tools available)" in the summary scorecard. The other three dimensions (Completeness, Correctness, Coherence) function normally.
