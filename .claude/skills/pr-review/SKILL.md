---
name: pr-review
description: "Structured code review checklist for automated and manual PR reviews. Provides severity classification, review priorities, and formatting standards. Use when reviewing PRs, when asked to review code, or when the Claude PR Review workflow triggers."
---

# PR Review Skill

Loaded during PR reviews for structured, actionable feedback.

## Severity definitions

| Level | Definition | Action |
|-------|-----------|--------|
| **CRITICAL** | Outage, security breach, or data loss if merged | Inline comment + block merge recommendation |
| **HIGH** | Logic bug, race condition, unhandled error path | Inline comment with suggested fix |
| **MEDIUM** | Performance regression, missing validation | Summary only, inline if location-specific |
| **LOW** | Minor improvement | Summary only, max 3 nits per review |

## Review checklist

**Security (check first):** injection, auth/authz changes, hardcoded secrets, input validation, unsafe eval/deserialization.

**Correctness:** logic errors, null/undefined handling, error paths, silent error swallowing (`catch { return null }`), race conditions, edge cases (empty, zero, negative, max).

**Performance:** N+1 queries, unnecessary allocations, missing pagination, expensive sync operations.

**Tests (if in diff):** deletion test (does test fail if function body deleted?), no weak sole assertions (`toBeDefined()`), no hardcoded lookup tables, mock discipline.

## Path-specific focus

- `src/auth/**`, `**/middleware/**` — security: auth flows, token handling, RBAC
- `**/*.test.*`, `**/tests/**` — test quality: deletion test, assertion strength
- `**/api/**`, `**/routes/**` — input validation, error responses, API contracts
- `**/migrations/**` — reversibility, data loss risk
- `**/config/**` — secret exposure, environment-specific values

## What NOT to review

Formatting, import ordering, stylistic naming, framework boilerplate, generated files. Leave these to linters.

## Comment format

Every inline comment must have: severity tag in bold, what's wrong, why it matters, and a suggested fix.

Post one summary comment per review with a severity count table and a one-paragraph assessment.

## Cross-references

Read `CLAUDE.md` and `.claude/rules/` for project conventions. See `rules/testing.md` for test standards and `rules/code-quality.md` for quality checks.
