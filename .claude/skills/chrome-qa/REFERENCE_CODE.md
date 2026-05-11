# Reference Code for Data Validation

JavaScript functions for use with `evaluate_script()`. Adapt these to the specific page and components you are testing.

---

## KPI Value Check

Checks for undefined/NaN in KPI elements.

```javascript
() => {
  const kpis = document.querySelectorAll('[data-testid*="kpi"], [data-testid*="metric"], [data-testid*="summary"]');
  return Array.from(kpis).map(kpi => ({
    testid: kpi.dataset?.testid,
    value: (kpi.querySelector('[data-testid*="value"]')?.textContent || kpi.textContent || '').trim(),
    hasUndefined: kpi.textContent?.includes('undefined'),
    hasNaN: kpi.textContent?.includes('NaN')
  }));
}
```

---

## Business Logic Validation

Validates displayed metrics are within expected bounds.

```javascript
() => {
  const issues = [];

  // Check count values (quantities, totals)
  document.querySelectorAll('[data-testid*="count"], [data-testid*="quantity"], [data-testid*="total-items"]').forEach(el => {
    const text = el.textContent || '';
    const value = parseInt(text.replace(/[,\s]/g, ''), 10);
    if (!isNaN(value)) {
      if (value < 0) issues.push({ metric: 'count', value: text, issue: 'Negative count', element: el.getAttribute('data-testid') });
    }
  });

  // Check monetary values (prices, totals, amounts)
  document.querySelectorAll('[data-testid*="price"], [data-testid*="spend"], [data-testid*="amount"], [data-testid*="total"], [data-testid*="revenue"]').forEach(el => {
    const text = el.textContent || '';
    const value = parseFloat(text.replace(/[^0-9.,-]/g, '').replace(',', '.'));
    if (!isNaN(value)) {
      if (value < 0) issues.push({ metric: 'monetary', value: text, issue: 'Negative amount', element: el.getAttribute('data-testid') });
      if (value > 1000000) issues.push({ metric: 'monetary', value: text, issue: 'Suspiciously high value', element: el.getAttribute('data-testid') });
    }
  });

  // Check status values
  // Customize: add your application's valid status values
  document.querySelectorAll('[data-testid*="status"]').forEach(el => {
    const text = (el.textContent || '').trim();
    if (text && (text === '[object Object]' || text === 'undefined' || text === 'NaN')) {
      issues.push({ metric: 'status', value: text, issue: 'Invalid status display', element: el.getAttribute('data-testid') });
    }
  });

  // Check for suspicious dates
  document.querySelectorAll('[data-testid*="date"]').forEach(el => {
    const text = el.textContent || '';
    if (text.includes('0001-01-01') || text.includes('01/01/0001')) {
      issues.push({ metric: 'date', value: text, issue: 'Default date instead of null - render as N/A' });
    }
    const year = text.match(/20\d{2}/)?.[0];
    if (year) {
      const yearNum = parseInt(year, 10);
      const currentYear = new Date().getFullYear();
      if (yearNum > currentYear + 3) issues.push({ metric: 'date', value: text, issue: 'Date too far in future' });
    }
  });

  return { valid: issues.length === 0, issues };
}
```

---

## Cross-Field Consistency Check

Validates related fields are consistent with each other.

```javascript
() => {
  const results = { consistent: true, checks: [], issues: [] };

  // Check: item count vs total amount
  const countEl = document.querySelector('[data-testid*="item-count"], [data-testid*="total-items"]');
  const amountEl = document.querySelector('[data-testid*="total-spend"], [data-testid*="total-amount"]');

  if (countEl && amountEl) {
    const count = parseInt(countEl.textContent?.replace(/[,\s]/g, '') || '', 10);
    const amount = parseFloat(amountEl.textContent?.replace(/[^0-9.,-]/g, '').replace(',', '.') || '');
    if (count === 0 && amount > 0) {
      results.consistent = false;
      results.issues.push('0 items but amount is ' + amount + ' - check filtering logic');
    }
    if (count > 0 && amount === 0) {
      results.consistent = false;
      results.issues.push(count + ' items but 0 amount - check aggregation query');
    }
    results.checks.push({ check: 'count_vs_amount', count, amount });
  }

  // Check: category should be null/N/A when count is 0
  const categoryEl = document.querySelector('[data-testid*="top-category"], [data-testid*="primary-category"]');
  if (countEl && categoryEl) {
    const count = parseInt(countEl.textContent?.replace(/[,\s]/g, '') || '', 10);
    const category = categoryEl.textContent?.trim();
    if (count === 0 && category && category !== 'N/A' && category !== '—' && category !== '-') {
      results.consistent = false;
      results.issues.push('0 items but category is "' + category + '" - should be null/N/A');
    }
    results.checks.push({ check: 'count_vs_category', count, category });
  }

  return results;
}
```

---

## Type Compatibility Check

Detects common type rendering errors.

```javascript
() => {
  const issues = [];

  // Check for [object Object] in text (failed object rendering)
  document.querySelectorAll('td, span, div, p').forEach(el => {
    if (el.textContent?.includes('[object Object]')) {
      issues.push({
        element: el.className || el.tagName,
        issue: 'Object rendered as string',
        text: el.textContent?.substring(0, 100)
      });
    }
  });

  // Check for NaN (number parsing failed)
  document.querySelectorAll('[data-testid^="kpi-"], [data-testid*="value"], [data-testid*="amount"]').forEach(el => {
    if (el.textContent?.includes('NaN')) {
      issues.push({
        testid: el.getAttribute('data-testid'),
        issue: 'NaN displayed',
        text: el.textContent
      });
    }
  });

  // Check for literal 'undefined' string
  document.querySelectorAll('td, [data-testid]').forEach(el => {
    if (el.textContent === 'undefined' || el.textContent?.includes('undefined')) {
      issues.push({
        element: el.getAttribute('data-testid') || el.className,
        issue: 'Undefined displayed as string',
        text: el.textContent?.substring(0, 100)
      });
    }
  });

  return { hasIssues: issues.length > 0, issues };
}
```

---

## Table Row Check

Verifies tables have data rows.

```javascript
() => {
  const tables = document.querySelectorAll('table, [data-testid*="table"]');
  return Array.from(tables).map(t => ({
    testid: t.dataset?.testid || 'unnamed',
    rowCount: t.querySelectorAll('tbody tr').length
  }));
}
```

---

## Chart Rendering Check

Verifies chart SVGs are rendered.

```javascript
() => {
  const charts = document.querySelectorAll('[data-testid*="chart"]');
  return Array.from(charts).map(c => ({
    testid: c.dataset?.testid,
    hasSvg: c.querySelector('svg') !== null
  }));
}
```

---

## Monetary Format Check

Validates monetary values display correctly.

```javascript
// Customize: adjust the currency pattern for your application's locale
() => {
  const moneyPattern = /[\d.,]+/;
  const amounts = document.querySelectorAll('[data-testid*="amount"], [data-testid*="price"], [data-testid*="spend"], [data-testid*="total"]');

  return Array.from(amounts).map(el => ({
    testid: el.getAttribute('data-testid'),
    value: el.textContent?.trim(),
    validFormat: moneyPattern.test(el.textContent || '') || el.textContent?.includes('N/A') || el.textContent?.trim() === '0' || el.textContent?.trim() === '0.00'
  }));
}
```

---

## Semantic Data Quality Check

Checks if all KPI values are zero (indicates potential data issue).

```javascript
() => {
  const main = document.querySelector('main, [data-testid="page-content"], #app');
  const text = main?.innerText || '';

  const numberPattern = /[\d,]+\.?\d*/g;
  const numbers = text.match(numberPattern)?.map(n => parseFloat(n.replace(/,/g, ''))) || [];

  const kpiValues = numbers.filter(n => !isNaN(n) && n >= 0);

  const allZero = kpiValues.length > 3 && kpiValues.every(v => v === 0);
  const uniqueValues = new Set(kpiValues);
  const suspiciousUniformity = kpiValues.length > 5 && uniqueValues.size === 1;

  return {
    status: allZero ? 'WARN' : 'PASS',
    kpiCount: kpiValues.length,
    allZero,
    suspiciousUniformity,
    warning: allZero
      ? 'All KPI values are 0 - possible empty dataset or API returning no data for selected filters'
      : null
  };
}
```
