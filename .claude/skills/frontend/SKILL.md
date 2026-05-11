---
name: frontend
description: "Use when editing TypeScript/React frontend files (.tsx, .ts, .jsx). Enforces functional components, hooks patterns, strict TypeScript, and test selector discipline."
---

# Frontend React + TypeScript Skill

Loaded when working on frontend files. Read existing components first — match their patterns.

## Hard rules

1. **Functional components only.** No class components in new code.
2. **No `any` type** in committed code. Use `unknown` and narrow.
3. **Component file = `PascalCase.tsx`.** One component per file.
4. **Explicit return types** on all exported functions and hooks.
5. **Test selectors:** `data-testid="kebab-case-purpose"` on interactive elements. Never select by text, class, or position.
6. **No inline hardcoded design values.** Use CSS variables, design tokens, or your design system.

## Patterns

- **Components:** typed props interface, destructured with defaults, `data-testid` on testable elements.
- **Hooks:** live in `src/hooks/`, named `useThing.ts`. Return typed objects, not tuples for complex hooks.
- **State:** use your team's library (Redux Toolkit, Zustand, Jotai, Context). One store per logical domain.
- **Server state:** use a data-fetching library (TanStack Query, SWR) — not raw `fetch()` in components.

## Anti-patterns to refuse

- Class components in new code.
- `as any` casts.
- `dangerouslySetInnerHTML` with user-provided content.
- Direct `fetch()` in components — use an API client layer.
- Inline hardcoded colors, spacing, or typography.
- Importing state from one component into another.

## Customization points

- **State library:** pick one and enforce consistently.
- **CSS approach:** CSS Modules, Tailwind, styled-components, or design tokens.
- **API client:** shared layer, not per-component fetch calls.

## When unsure

Check `src/components/` for existing patterns. Read `CLAUDE.md`. For test selectors, see the `playwright-e2e` skill.
