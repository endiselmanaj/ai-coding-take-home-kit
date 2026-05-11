---
name: chrome-qa
description: "Chrome DevTools MCP browser automation and visual validation for verifying frontend quality. Use when validating generated UI, testing a running dev server, or doing QA on web frontends. Requires the chrome-devtools MCP server."
---

# Chrome QA Skill

Browser-based validation for web frontends using Chrome DevTools MCP.

## Prerequisites

The `chrome-devtools` MCP server must be configured in `.claude/mcp.json`. If missing, add:

```json
{
  "chrome-devtools": {
    "command": "npx",
    "args": ["-y", "chrome-devtools-mcp@latest"]
  }
}
```

---

## Multi-Agent Architecture

Testing runs in **parallel** with 3 specialized agents:

```
Orchestrator (builds & starts dev server)
    |
    +---> visual-validator    -> Page load, screenshots
    |
    +---> interaction-tester  -> Forms, filters, navigation
    |
    +---> data-validator      -> Console, API, data display, business logic
```

Each agent has an isolated Chrome instance and returns a JSON result.

---

## Agent File Requirements

Before starting validation, each agent MUST read its reference files using the `Read` tool:

| Agent | Required Reads |
|-------|----------------|
| `visual-validator` | `VISUAL_VALIDATOR.md`, `COMMON_PATTERNS.md` |
| `interaction-tester` | `INTERACTION_TESTER.md`, `COMMON_PATTERNS.md` |
| `data-validator` | `DATA_VALIDATOR.md`, `COMMON_PATTERNS.md`, `REFERENCE_CODE.md` |

**Files are located in `.claude/skills/chrome-qa/`**

---

## Validation Priority Matrix

| Priority | Validation | FAIL If |
|----------|------------|---------|
| **P0** | Page loads | Timeout or blank screen |
| **P0** | API calls succeed | 4xx/5xx responses |
| **P0** | API responses have data | Empty `[]` or `{}` |
| **P0** | No critical JS errors | Uncaught errors in console |
| **P0** | Data values valid | Impossible metric values (negative counts, NaN) |
| **P1** | Filters work | No refetch after filter change |
| **P1** | KPIs display correctly | "undefined", "NaN" shown |
| **P2** | Navigation works | Broken routes, 404 pages |
| **P2** | Forms submit | JS error on submit |

---

## Reference Files

| File | Purpose |
|------|---------|
| [VISUAL_VALIDATOR.md](VISUAL_VALIDATOR.md) | Visual validation checklist and edge cases |
| [INTERACTION_TESTER.md](INTERACTION_TESTER.md) | Filter, form, and navigation testing patterns |
| [DATA_VALIDATOR.md](DATA_VALIDATOR.md) | Business logic rules and validation examples |
| [COMMON_PATTERNS.md](COMMON_PATTERNS.md) | Error patterns, quick fixes, anti-patterns |
| [REFERENCE_CODE.md](REFERENCE_CODE.md) | JavaScript validation functions for evaluate_script |

---

## Feedback Loop

If validation fails:

```
Validation FAIL
     |
     v
Collect issues from all agents
     |
     v
Send to implementer with fixes
     |
     v
Re-validate (iteration 1)
     |
     v
If still FAIL -> Fix again (iteration 2)
     |
     v
If still FAIL -> Report final failure
```

Maximum 2 fix iterations before reporting failure.

---

## Screenshot Handling (CRITICAL)

**CRITICAL: Always save screenshots to `screenshots/` directory and then Read the file.**

Screenshots returned directly will fail if >1MB. You MUST:
1. Save to file using `filePath` parameter
2. Use `Read` tool to view the saved screenshot

```
# CORRECT - save to screenshots/, then read
mcp__chrome-devtools__take_screenshot(fullPage=true, filePath="screenshots/visual.jpeg", format="jpeg", quality=80)
Read: screenshots/visual.jpeg

# WRONG - will error on large screenshots
mcp__chrome-devtools__take_screenshot(fullPage=true)
```

---

## Tool Invocation (IMPORTANT)

The naming convention is: `mcp__{server-name}__{tool-name}`

For the `chrome-devtools` MCP server, all tools are:
- `mcp__chrome-devtools__navigate_page`
- `mcp__chrome-devtools__take_screenshot`
- `mcp__chrome-devtools__take_snapshot`
- `mcp__chrome-devtools__wait_for`
- `mcp__chrome-devtools__click`
- `mcp__chrome-devtools__fill`
- `mcp__chrome-devtools__evaluate_script`
- `mcp__chrome-devtools__list_network_requests`
- `mcp__chrome-devtools__get_network_request`
- `mcp__chrome-devtools__list_console_messages`

**Short names like `navigate_page` or `take_screenshot` do NOT exist as tools.**

```
# CORRECT - direct MCP tool invocation
mcp__chrome-devtools__navigate_page(url="http://localhost:5173")

# WRONG - short names don't exist
navigate_page(url="http://localhost:5173")

# WRONG - Skill tool is for Claude Code skills, NOT MCP tools
Skill(skill="mcp__chrome-devtools__navigate_page", args="...")
```
