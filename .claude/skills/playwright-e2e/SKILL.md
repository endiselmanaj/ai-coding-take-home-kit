---
name: playwright-e2e
description: "Use when writing end-to-end tests with Playwright, when the task involves browser-level testing, or when the user mentions E2E testing. Enforces the page-object pattern, data-testid selectors, and structured test composition."
---

# Playwright E2E Skill

E2E tests are the top of the testing pyramid: few, slow, brittle. Use only where full stack integration value is worth the cost.

## When to write E2E tests

- User-visible feature crossing backend + frontend
- Critical path that breaks the business if it regresses (login, checkout, order flow)
- Bug that escaped to production due to an integration gap

## When NOT to write E2E tests

- Logic coverable by unit or integration tests
- Pure UI styling or single-component validation
- Business rule edge cases (use unit tests)

## Hard rules

1. **Page object pattern.** Tests interact through page objects, never the DOM directly.
2. **`data-testid` selectors only.** No CSS classes, text matchers, or XPath.
3. **Tag tests:** `@smoke`, `@critical`, `@flaky` for selective CI runs.
4. **No hardcoded waits.** Use `waitFor` on a meaningful selector, never `waitForTimeout`.
5. **Network mocking for third-party only.** Real backend in CI.
6. **One assertion per test** ideally. Multiple `expect()` acceptable for a single user outcome.

## Project structure

```
tests/e2e/
├── pages/           # Page objects (locators + actions, no assertions)
├── fixtures/        # Auth fixtures, test helpers
└── tests/           # Test specs grouped by feature
```

## Key patterns

- **Page objects:** constructor takes `Page`, define locators as readonly properties, `goto()` and action methods. No assertions in page objects.
- **Fixtures:** provide pre-authenticated context via `test.extend<Fixtures>()`. Don't log in inside every test.
- **Selectors:** `data-testid="kebab-case-purpose"` in components. Decouples test selectors from UI text (i18n-safe).
- **CI:** smoke suite on PR, full suite on main merge and nightly.

## Forbidden selectors

- `page.locator('.btn-primary')` — class can change
- `page.getByText('Add item')` — text changes with i18n
- `page.locator('button:nth-child(3)')` — position can change
- XPath selectors — brittle

## Anti-patterns to refuse

- `page.waitForTimeout(2000)` — flaky.
- Mocking your own backend in E2E — defeats the purpose.
- Tests named `test 1`, `test 2` — demand behavior names.
- One mega-test covering 50 steps — break it apart.

## When unsure

Look at existing tests in `tests/e2e/`. For component tests, use Vitest/Jest, not Playwright. For backend tests, see the `tdd` skill.
