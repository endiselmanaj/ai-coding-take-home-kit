# Interaction Tester Reference

Examples and edge cases for the `interaction-tester` agent.

> Core instructions are in the agent prompt. This file provides supplementary examples.

---

## Element Interaction Quick Reference

| Action | Tool |
|--------|------|
| Click | `click(uid="...")` |
| Double click | `click(uid="...", dblClick=true)` |
| Fill input/select | `fill(uid="...", value="...")` |
| Hover | `hover(uid="...")` |

---

## Filter / Selector Testing

### Finding Selectors

Look for in snapshot:
- `data-testid="..."` attributes (preferred)
- `role="combobox"` or `role="listbox"`
- `<select>` elements
- State-store-connected filter components

### Dropdown Pattern

```
# Click to open dropdown
click(uid="<dropdown-trigger-uid>")

# Wait for options, then click option
click(uid="<option-uid>")

# Verify data refetch happened
list_network_requests() — count should increase
```

---

## Form Testing

### Submit Flow

```
# Fill required fields
fill(uid="<name-input>", value="Test Item")
fill(uid="<quantity-input>", value="5")

# Submit
click(uid="<submit-button>")

# Check for errors
list_console_messages(types=["error"])

# Verify success state
take_snapshot() — look for success message or navigation
```

### Validation Testing

```
# Submit with empty required fields
click(uid="<submit-button>")

# Check for validation messages
take_snapshot() — look for error messages near fields
```

---

## Date Filter Edge Cases

### Testing Invalid Dates

```
# Partial date entry
fill(uid="<date-input-uid>", value="0")
list_console_messages(types=["error"])
# PASS: No errors | FAIL: RangeError: Invalid time value

# Invalid date
fill(uid="<date-input-uid>", value="9999-99-99")
list_console_messages(types=["error"])
# PASS: No errors | FAIL: JavaScript errors
```

---

## Navigation Testing

### Route Changes

```
# Click navigation link
click(uid="<nav-link>")

# Verify URL changed
evaluate_script(() => window.location.pathname)

# Verify content loaded
take_snapshot() — look for expected page content
```

---

## Example PASS Response

```json
{
  "agent": "interaction-tester",
  "status": "PASS",
  "checks": {
    "filter_select": {"status": "PASS", "found": true, "triggered_refetch": true, "evidence": "Request count 5->6"},
    "date_filter": {"status": "PASS", "found": true, "triggered_refetch": true, "evidence": "Date change triggered refetch"},
    "form_submit": {"status": "PASS", "found": true, "submitted": true, "errors_after": []},
    "navigation": {"status": "PASS", "routes_tested": 3, "all_loaded": true}
  },
  "issues": []
}
```

---

## Example FAIL Response

```json
{
  "agent": "interaction-tester",
  "status": "FAIL",
  "checks": {
    "filter_select": {"status": "FAIL", "found": true, "triggered_refetch": false, "evidence": "Count unchanged after selection"},
    "date_filter": {"status": "SKIPPED", "evidence": "No date inputs found"},
    "form_submit": {"status": "PASS", "found": true, "submitted": true, "errors_after": []},
    "navigation": {"status": "FAIL", "routes_tested": 3, "all_loaded": false, "broken": ["/items/new"]}
  },
  "issues": [
    "Filter: No refetch on change - check reactive dependencies",
    "Navigation: /items/new returns blank page - check route definition"
  ]
}
```

---

## Edge Cases

### No Filters Found

If snapshot shows no filter elements:
- Mark `filter_select` as SKIPPED (not all pages have filters)
- Note in evidence: "No filter elements found on this page"

### Multiple Dropdowns

If multiple selectors present:
- Test the one with relevant `data-testid` first
- Other dropdowns may be secondary filters (date range, status, etc.)

### Form Not Found

If no form elements in snapshot:
- Mark `form_submit` as SKIPPED
- Only FAIL if the page is expected to have a form
