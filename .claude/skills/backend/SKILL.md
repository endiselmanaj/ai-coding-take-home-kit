---
name: backend
description: "Use when editing C# / .NET backend files (.cs). Enforces .NET best practices for async correctness, structured logging, exception handling, and type safety."
---

# Backend .NET Skill

Loaded when working on C# files. Read existing code in the project first — consistency beats individually optimal style.

## Hard rules

1. **Collections:** `List<T>` or `IReadOnlyList<T>` at public boundaries. Never `IEnumerable<T>` across a service or controller boundary.
2. **Member ordering:** const → static → fields → constructors → properties → methods (public → internal → private).
3. **Exception handling:** never catch `Exception` without context-aware logging and rethrow. Prefer domain exceptions over generic ones.
4. **Async:** suffix `Async`, propagate `CancellationToken`, no `async void`.
5. **Logging:** structured templates only — `logger.LogInformation("Order {OrderId} processed", id)`. Never string-interpolate the message.
6. **Nullable reference types:** enabled, annotate correctly. No `!` operator without a comment explaining why.

## Soft rules

- Primary constructors for DI-resolved classes.
- File-scoped namespaces.
- Record types for DTOs.
- Pattern matching over chained `if` branches.
- Expression-bodied members for one-liners.

## Anti-patterns to refuse

- `catch (Exception) { return null; }` — silently swallows bugs.
- `IEnumerable<T>` from a public method — materialise as `List<T>`.
- `Console.WriteLine` in `src/` — use `ILogger<T>`.
- Manual JSON string parsing when a model exists.

## Customization points

- **JSON serializer:** choose Newtonsoft.Json or System.Text.Json for the project.
- **ORM:** configure conventions for your ORM (EF Core, Dapper, etc.).
- **Project paths:** update to match your solution structure.

## When unsure

Read `CLAUDE.md` at the repo root. Defer to existing patterns in nearby files.
