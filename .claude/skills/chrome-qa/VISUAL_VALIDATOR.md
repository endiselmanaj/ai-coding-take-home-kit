# Visual Validator Reference

Examples and edge cases for the `visual-validator` agent.

> Core instructions are in the agent prompt. This file provides supplementary examples.

> **CRITICAL**: Save all screenshots to `screenshots/` and read with `Read` tool. See SKILL.md for details.

---

## Visual Checklist

> **Note**: Use full MCP tool names (e.g., `mcp__chrome-devtools__take_screenshot`). See SKILL.md for details.

| Check | How to Verify | PASS | FAIL |
|-------|---------------|------|------|
| Content renders | `mcp__chrome-devtools__take_screenshot` | Page shows content | White/blank page |
| Not stuck loading | `mcp__chrome-devtools__take_screenshot` | Data visible | Spinner still showing |
| Layout correct | `mcp__chrome-devtools__take_screenshot` | Grid aligned, no overlap | Elements overlapping |
| Structure exists | `mcp__chrome-devtools__take_snapshot` | Key elements in tree | Missing elements |
| No error boundary | `mcp__chrome-devtools__take_screenshot` | Normal content | Red error message |

---

## Common Issues

| Symptom | Likely Cause | Evidence to Capture |
|---------|--------------|---------------------|
| Blank page | JS crash before render | Screenshot showing white |
| Stuck spinner | Data fetch hanging | Screenshot showing loader |
| Error boundary | Uncaught component exception | Screenshot of error message |
| Missing elements | Component not mounted | Snapshot showing missing nodes |

---

## Example PASS Response

```json
{
  "agent": "visual-validator",
  "status": "PASS",
  "checks": {
    "page_loaded": {"status": "PASS", "evidence": "Page loaded in 3s, content visible"},
    "no_blank_screen": {"status": "PASS", "evidence": "Data table and form elements visible"},
    "layout_correct": {"status": "PASS", "evidence": "Grid layout, proper spacing"},
    "screenshot_taken": {"status": "PASS", "path": "screenshots/visual.jpeg"}
  },
  "issues": []
}
```

---

## Example FAIL Response

```json
{
  "agent": "visual-validator",
  "status": "FAIL",
  "checks": {
    "page_loaded": {"status": "PASS", "evidence": "Page loaded successfully"},
    "no_blank_screen": {"status": "FAIL", "evidence": "Only loading spinner visible after 15s"},
    "layout_correct": {"status": "SKIPPED", "evidence": "Cannot verify - content not rendered"},
    "screenshot_taken": {"status": "PASS", "path": "screenshots/visual.jpeg"}
  },
  "issues": [
    "Page: Stuck on loading spinner - data fetch may be hanging",
    "API: Check network requests for errors or missing parameters"
  ]
}
```

---

## Edge Cases

### Partially Loaded State

If some content renders but not all:
- Mark `no_blank_screen` as PASS (content visible)
- Mark `layout_correct` as FAIL if missing sections
- Note which sections are missing in issues

### Error Boundary Visible

If an error boundary or unhandled error shows:
- Mark `no_blank_screen` as FAIL
- Capture the error message in screenshot
- Add issue: "Error boundary triggered - check console for uncaught error"
