# Common Patterns Reference

Quick reference for error patterns, fixes, and anti-patterns.

---

## Error Patterns & Quick Fixes

### API Errors

| Error | Cause | Fix |
|-------|-------|-----|
| Empty response `[]` | Invalid params or no data | Check query parameters and filters |
| No API calls | Reactive dependency not triggering | Check state dependencies and watchers |
| 401 Unauthorized | Bad or expired token | Check auth middleware and token refresh |
| 422 Unprocessable | Invalid param combination | Validate request before sending |
| CORS error | Missing CORS policy | Add origin to backend CORS configuration |

### Filter Errors

| Error | Cause | Fix |
|-------|-------|-----|
| No filter component | Component missing | Add with `data-testid="..."` |
| No refetch on change | Missing reactive dependency | Add filter value to state/effect dependencies |
| Date filter broken | Date state not connected | Connect date state to API call params |

### Form Errors

| Error | Cause | Fix |
|-------|-------|-----|
| Submit does nothing | Event handler missing | Add submit handler to form |
| Validation not shown | Form binding not connected | Check two-way binding on inputs |
| Stale data after submit | Cache not invalidated | Refetch or invalidate state store |

### Display Errors

| Error | Cause | Fix |
|-------|-------|-----|
| KPI shows "undefined" | Wrong property path | Use `data?.field ?? 0` |
| KPI shows "NaN" | Math on undefined | Check value before calculation |
| Table empty | Data not mapped | Verify array mapping in template |
| Chart blank | Container has no height | Add explicit height style |
| `[object Object]` | Rendering object as string | Use `obj.fieldName` not `obj` |

---

## Anti-Patterns

### Reading Source Code

```
# WRONG - validators should NOT do this
Read: src/App.tsx
Grep: pattern in src/
```

Why: Code might look fine but have runtime errors. Only browser testing reveals actual behavior.

### Skipping Interaction Tests

```
# WRONG - assuming filters work
mcp__chrome-devtools__take_snapshot()  # Found filter element
# Done! Report PASS
```

Why: Element existing doesn't mean it triggers refetch. Must click and verify.

### Only Checking Status Codes

```
# WRONG - incomplete check
mcp__chrome-devtools__list_network_requests()
# All 200! Report PASS
```

Why: A 200 response can return empty data `[]`. Always check response body.

### Using Short Tool Names

```
# WRONG - short names don't exist as tools
navigate_page(url="http://localhost:5173")
take_screenshot(fullPage=true)

# CORRECT - use full MCP tool names
mcp__chrome-devtools__navigate_page(url="http://localhost:5173")
mcp__chrome-devtools__take_screenshot(fullPage=true, filePath="screenshots/visual.jpeg")
```

Why: MCP tools use the naming convention `mcp__{server-name}__{tool-name}`.

### Using Skill Tool for MCP Operations

```
# WRONG - Skill tool is for Claude Code skills, NOT MCP tools
Skill(skill="mcp__chrome-devtools__navigate_page", args="...")

# CORRECT - invoke MCP tools directly
mcp__chrome-devtools__navigate_page(url="http://localhost:5173")
```

Why: The `Skill` tool is for Claude Code skills, not for MCP tool invocation.

---

## Console Warnings to Ignore

| Warning | Source | Reason |
|---------|--------|--------|
| Framework dev-mode warnings | Dev build | Development-only warnings, not runtime errors |
| HMR / hot reload messages | Bundler (Vite, webpack, etc.) | Hot module reload messages during development |
| Chart dimension warnings | Chart libraries | Fires during initial render before container dimensions are computed |

---

## Best Practices

1. **Wait for content** before taking screenshots
2. **Verify response body**, not just status codes
3. **Test interactions** - click buttons, change filters, submit forms
4. **Use `evaluate_script`** to check actual DOM values
5. **Record baseline counts** before/after interactions
6. **Return actionable errors** with format: `<Component>: <Problem> - <Fix>`
