# Code Quality Rules

These rules apply to all work in this project, regardless of stack.

1. **No secrets in committed files.** Never store API keys, tokens, passwords, or PII in source code. Use environment variables or secret management tools.

2. **Plan before multi-file changes.** For any change touching more than one file, output the plan and wait for approval before implementing.

3. **Surface risk.** If a change has security, performance, or compliance implications, name them in the plan. Do not proceed without acknowledgment.

4. **Verify every dependency exists and is safe.** Before suggesting any import, package, or API, confirm it exists on the package registry, is not deprecated, and has no known vulnerabilities. AI models hallucinate package names — attackers register these as malware (slopsquatting).

5. **No refactoring or features outside scope.** Do only what was requested. Do not add unrequested features, error handling for impossible scenarios, logging, configuration, or abstractions. Scope creep in features is as dangerous as scope creep in refactoring. If you notice improvements, mention them but do not implement.

6. **Do not bypass quality gates.** If a linter, formatter, or test fails, fix the underlying issue — not the gate. Never use `--no-verify`, `// eslint-disable`, or `#pragma warning disable` to silence a legitimate check.

7. **AI review is advisory.** Automated review comments are suggestions. Final approval and merge decisions are always owned by a human reviewer.

8. **Prefer the simplest solution.** If 50 lines solve the problem, do not write 200. Do not add abstractions, configuration layers, or defensive code beyond what the task requires. Three similar lines are better than a premature abstraction.

9. **Reuse before creating.** Before generating new code, search for existing utilities, helpers, or patterns in the codebase that can be reused or extended. AI-assisted codebases accumulate duplicate code at 8x the normal rate.

10. **Follow existing patterns — do not invent new ones.** AI-generated code must match the codebase's existing style, naming conventions, error handling, and architectural idioms. When unsure, examine existing code first. Each PR that introduces a new pattern erodes architectural consistency.

11. **Ask when requirements are ambiguous.** When a requirement has multiple valid interpretations, surface the ambiguity and ask for clarification rather than silently choosing one. State assumptions explicitly. Do not guess.

12. **No silent error swallowing.** Never use fallback values (`??`, `||`, `try/catch returning null`) to mask data that should not be missing. If data is unexpectedly absent, throw an error — silent fallbacks hide upstream bugs.
