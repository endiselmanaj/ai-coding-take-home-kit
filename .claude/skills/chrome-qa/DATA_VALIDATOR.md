# Data Validator Reference

Business logic rules and examples for the `data-validator` agent.

> Core instructions are in the agent prompt. This file provides business logic tables and detailed examples.
> For JavaScript validation functions, see [REFERENCE_CODE.md](REFERENCE_CODE.md).

---

## Application Metric Bounds

<!-- Add your domain-specific metrics here. The table below shows generic metric types. -->

| Metric Type | Valid Range | Fail Condition | Example Issue |
|-------------|-------------|----------------|---------------|
| Count / quantity | >= 0, integer | Negative or non-integer | "-3 items" |
| Monetary value | >= 0, decimal(2) | Negative, NaN, rounding error | "-150.00" total |
| Percentage | 0–100 | Negative, > 100, NaN | "125%" completion |
| Status enum | Defined set | Unknown status string | "UNKNOWN" status |
| Date field | <= today (unless future-dated), ISO 8601 | Default date instead of null | "0001-01-01" shown |
| Text / label | String or null | `[object Object]`, `undefined` | "undefined" displayed |

---

## Cross-Field Consistency

<!-- Customize these relationships for your domain. -->

| Relationship | Valid | Invalid |
|--------------|-------|---------|
| Count vs total | 0 items → 0 spend | 0 items but positive spend |
| Empty entity | All aggregates zero/null | Non-zero values with no source data |
| Collections | Non-null (empty list) | null rendered as "null" or crash |
| Calculated fields | Sum of parts = total | Parts don't add up to displayed total |

---

## Date Logic Validations

| Check | Valid | Invalid |
|-------|-------|---------|
| Record dates | Within reasonable range of today | Year 0001, 2099, or null rendered as date |
| Date ranges | from < to | to < from |
| Historical reports | Dates in the past | Future dates in "last month" |
| Null dates | Displayed as "N/A" or "—" | Displayed as "0001-01-01T00:00:00" |

---

## Critical Console Errors

| Error Pattern | Meaning |
|---------------|---------|
| `Uncaught TypeError` | Runtime crash |
| `Uncaught ReferenceError` | Undefined variable |
| Framework warnings with error | Component crash |
| `Invalid hook call` | Framework API usage error |
| `Failed to fetch` | Network error |
| `Cannot find module` | Missing dependency |
| `RangeError: Invalid time value` | Date handling error |

**Ignore:** framework dev-mode warnings, HMR updates, deprecation notices

---

## HTTP Status Reference

| Status | Action |
|--------|--------|
| 200 | Check response body has data |
| 204 | PASS (expected for some endpoints) |
| 400-404 | FAIL - check parameters/endpoint |
| 422 | FAIL - invalid parameter combination |
| 429 | Retry after delay |
| 500 | FAIL - API issue |

---

## Example PASS Response

```json
{
  "agent": "data-validator",
  "status": "PASS",
  "checks": {
    "business_logic": {
      "status": "PASS",
      "metric_validations": [
        {"metric": "item_count", "value": "12", "valid": true, "reason": "positive integer"},
        {"metric": "total_amount", "value": "15,450.00", "valid": true, "reason": "positive decimal"},
        {"metric": "top_category", "value": "Electronics", "valid": true, "reason": "known category string"}
      ],
      "cross_field_consistency": true,
      "issues": []
    },
    "kpi_values": {"status": "PASS", "any_undefined": false, "any_nan": false},
    "api_calls": {"status": "PASS", "total_requests": 3, "all_succeeded": true, "all_have_data": true},
    "console_errors": {"status": "PASS", "error_count": 0, "critical_errors": []}
  },
  "issues": []
}
```

---

## Example FAIL - Business Logic Violation

```json
{
  "agent": "data-validator",
  "status": "FAIL",
  "checks": {
    "business_logic": {
      "status": "FAIL",
      "metric_validations": [
        {"metric": "item_count", "value": "-3", "valid": false, "reason": "Negative count is impossible"},
        {"metric": "total_amount", "value": "NaN", "valid": false, "reason": "NaN indicates calculation error"}
      ],
      "cross_field_consistency": false,
      "issues": [
        "Count is negative - check query filtering logic",
        "Total is NaN - check decimal parsing"
      ]
    },
    "kpi_values": {"status": "FAIL", "any_undefined": false, "any_nan": true},
    "api_calls": {"status": "PASS", "total_requests": 3, "all_succeeded": true, "all_have_data": true},
    "console_errors": {"status": "PASS", "error_count": 0, "critical_errors": []}
  },
  "issues": [
    "BusinessLogic: Negative count - review WHERE clause for status filtering",
    "BusinessLogic: NaN total - review decimal parsing in aggregation service"
  ]
}
```

---

## Type Compatibility Issues

| Pattern | Meaning | Fix Suggestion |
|---------|---------|----------------|
| `[object Object]` | Rendering object as string | Use `obj.fieldName` not `obj` |
| `NaN` | Invalid number operation | Check value exists before calculation |
| `undefined` | Missing optional field | Use `field ?? 'N/A'` |
| Empty cells | Field path incorrect | Verify interface matches API response |
| `0001-01-01` | Default DateTime instead of null | Use nullable type and render null as "N/A" |

---

## Semantic Validation Example

**Scenario**: Page loads successfully but all KPI values are 0

```json
{
  "agent": "data-validator",
  "status": "WARN",
  "checks": {
    "page_load": "PASS",
    "api_requests": "PASS",
    "console_errors": "PASS",
    "kpi_display": "PASS",
    "semantic_quality": "WARN"
  },
  "issues": [],
  "warnings": [
    "All KPI values are 0 - this may indicate no data for the selected filters"
  ],
  "semantic_checks": {
    "all_kpis_zero": true,
    "kpi_count": 4,
    "recommendation": "Try a different entity or date range with actual data"
  }
}
```
