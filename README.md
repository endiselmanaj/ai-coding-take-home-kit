# Take-Home Kit — AI-Assisted Development with Claude Code

## Setup Prompt

Copy the prompt below and give it to Claude Code (or any AI coding assistant) in the target repo to set up everything automatically.

> I want to set up Claude Code with best-practice AI coding guardrails in this repo. Use the take-home kit at `/path/to/take-home-kit/` as the source.
>
> **Step 1 — Project files.** Copy these into the repo root:
> - `.claude/` directory (settings, rules, skills, agents, mcp.json)
> - `.github/workflows/` (claude-pr-review.yml and claude-assistant.yml)
> - `.githooks/pre-commit`
> - `quality-charter-template.md` into `docs/`
>
> **Step 2 — Create CLAUDE.md** at the repo root. It should contain:
> - A quality charter (test before implement, never mock own DB, gates, AI review is advisory, track metrics)
> - The project's actual stack (detect from package.json, .csproj, pyproject.toml, etc.)
> - A pointer to `.claude/skills/` for stack conventions and `.claude/rules/` for universal rules
> - "What Claude should do without being asked" — plan before multi-file changes, read relevant skill, refuse to write tests after implementation, surface risk, verify dependencies exist, ask when ambiguous
> - "What Claude should not do" — no new packages without surfacing, no scope creep, no modifying human tests, no bypassing gates, no secrets in code, no unnecessary abstractions, no silent error swallowing
>
> **Step 3 — Customize.** Edit the pre-commit hook to uncomment formatter/linter checks for our stack. Update `.claude/settings.json` to add stack-specific allowed Bash commands (e.g., `dotnet build`, `pytest`, `npm run build`).
>
> **Step 4 — User settings.** Install user-level safety guardrails from `user-settings/` into `~/.claude/` (settings.json, hooks, notifications, statusline).
>
> **Step 5 — Plugins.** Run `/plugin marketplace add obra/superpowers-marketplace` and `/plugin install superpowers@superpowers-marketplace`.
>
> **Step 6 — GitHub secret.** Tell me to add `ANTHROPIC_API_KEY` as a repo secret for the PR review and @claude workflows.

---

## What's in here

### Project files (committed to your repo)

```
.claude/
├── settings.json                      # Permissions, plugins (Superpowers), agent teams
├── mcp.json                           # MCP servers (Chrome DevTools)
│
├── rules/                             # Always-on (loaded at session start)
│   ├── testing.md                     #   10 rules: mocking discipline, deletion test,
│   │                                  #   no weak assertions, verify AI assertions, etc.
│   └── code-quality.md                #   12 rules: verify deps exist, prefer simplicity,
│                                      #   reuse before creating, no silent error swallowing, etc.
│
├── skills/                            # On-demand (loaded when Claude works on matching files)
│   ├── tdd/                           #   TDD with isolated RED/GREEN/REFACTOR subagents
│   │   ├── SKILL.md                   #     Universal orchestrator + auto stack detection
│   │   └── stacks/                    #     Stack-specific test guides
│   │       ├── dotnet.md              #       .NET — xUnit, FluentAssertions, Testcontainers
│   │       ├── react-typescript.md    #       React/TS — Vitest, RTL, MSW
│   │       ├── python.md              #       Python — pytest, httpx, respx, moto
│   │       └── java.md               #       Java — JUnit 5, AssertJ, Spring Boot Test
│   ├── backend/SKILL.md              #   .NET backend conventions
│   ├── frontend/SKILL.md             #   React + TypeScript conventions
│   ├── pr-review/SKILL.md            #   PR review severity classification + checklist
│   ├── playwright-e2e/SKILL.md       #   E2E with page-object pattern + data-testid
│   └── chrome-qa/                    #   Browser QA — 3 parallel validation agents
│       ├── SKILL.md                  #     Orchestrator
│       ├── COMMON_PATTERNS.md        #     Error patterns + quick fixes
│       ├── DATA_VALIDATOR.md         #     Business logic validation
│       ├── INTERACTION_TESTER.md     #     Form/filter/navigation testing
│       ├── VISUAL_VALIDATOR.md       #     Visual checks + screenshots
│       └── REFERENCE_CODE.md         #     JS validation functions for evaluate_script
│
└── agents/                            # Sub-agent definitions for delegated work
    ├── test-writer.md                 #   TDD RED phase — writes failing tests
    ├── implementer.md                 #   TDD GREEN phase — minimal implementation
    ├── refactorer.md                  #   TDD REFACTOR phase — improves with tests as safety net
    └── reviewer.md                    #   Advisory PR review
```

### GitHub Actions

```
.github/workflows/
├── claude-pr-review.yml               # Auto-reviews every PR (read-only, inline comments)
└── claude-assistant.yml               # Responds to @claude mentions (read-write, can push)
```

### Other project files

```
.githooks/pre-commit                   # Secrets scan + forbidden patterns + stack placeholders
quality-charter-template.md            # 5-clause quality charter template
ci-quality-gates-example.yml           # CI snippet (Azure Pipelines) — build, tests, coverage,
                                       #   security scan, AI advisory review
```

### User-level settings (per developer, not committed)

```
user-settings/
├── settings.json                      # Permissions deny list, hooks, plugins, statusline
├── statusline-command.sh              # Configurable status bar (dir, branch, model, context, usage)
├── hooks/
│   ├── validate-bash.sh              # Blocks dangerous commands (fork bombs, credential access, etc.)
│   └── log-instructions.sh           # Audit log of which instruction files load
└── notifications/
    └── notify.sh                     # Cross-platform desktop notifications (macOS/Linux/Windows)
```

---

## How it works

### TDD with isolated subagents

The `tdd` skill runs Red-Green-Refactor with three separate subagents. Isolation prevents test-implementation contamination — the test writer never sees implementation code.

- **RED** (test-writer) — writes the failing test from requirements only
- **GREEN** (implementer) — reads only the failing test, writes minimum code to pass
- **REFACTOR** (refactorer) — improves code with tests as safety net

Auto-detects the stack (`.csproj` → .NET, `package.json` with React → React/TS, `pyproject.toml` → Python, `pom.xml` → Java) and loads the matching guide from `tdd/stacks/`.

### AI PR review and @claude assistant

**`claude-pr-review.yml`** — automatic, read-only:
- Inline comments for CRITICAL/HIGH issues only, severity-rated summary
- Skips draft PRs, doc-only changes; cancels stale reviews on new pushes
- Noise filtering via Haiku classification

**`claude-assistant.yml`** — interactive, read-write:
- Responds to `@claude` in PR comments, review comments, and issues
- Full back-and-forth with complete conversation history
- Can push commits, run tests, make changes when asked
- Bot exclusion prevents infinite loops

### Quality rules (always loaded)

**`testing.md`** — 10 rules: mock at boundaries only, deletion test, no weak assertions (`toBeDefined()` as sole assertion), no hardcoded lookup tables, verify AI-generated assertions for correctness, favor integration over mocked unit tests.

**`code-quality.md`** — 12 rules: verify dependencies exist (slopsquatting defense), prefer simplicity (50 lines not 200), reuse before creating (8x duplication finding), follow existing patterns, ask when ambiguous, no silent error swallowing.

### Progressive skill loading

- **Rules** load at session start — universal, always-on
- **Skills** load on demand — only when Claude works on matching files
- **Stack guides** load when the TDD skill detects the project stack
- **Chrome QA companions** load when validation agents start

### Superpowers plugin

[Superpowers](https://github.com/obra/superpowers) adds structured workflows: `/brainstorm` for requirements, `/write-plan` for micro-task breakdown, `/execute-plan` for batched implementation with review checkpoints, plus systematic debugging and sub-agent-driven development.

### Browser QA

The `chrome-qa` skill runs 3 parallel validation agents via Chrome DevTools MCP: visual-validator (page load, screenshots), interaction-tester (forms, filters, navigation), data-validator (console errors, API responses, business logic).

### User-level safety guardrails

The `user-settings/` directory contains personal `~/.claude/` config that applies to all projects:
- **Deny list** — blocks `rm -rf` on system paths, `sudo`, `chmod 777`, `mkfs`, `dd`, `shutdown`, etc.
- **validate-bash.sh** — PreToolUse hook catching fork bombs, pipe-to-shell, credential access, env exfiltration, SSH key operations
- **notify.sh** — desktop notifications when Claude needs input or finishes a task
- **log-instructions.sh** — audit trail of which instruction files load and why
- **statusline-command.sh** — configurable status bar with context %, usage %, progress bar, pace marker

---

## Adoption order

1. **Week 1:** Copy `.claude/` into repo. Create a CLAUDE.md. Start using Claude Code.
2. **Week 2:** Add the `tdd` skill and `test-writer` agent. Run a TDD pair session.
3. **Week 3:** Wire the pre-commit hook. Enable the PR review workflow.
4. **Week 4:** Merge CI quality gates one at a time. Coverage floor first.
5. **Week 5:** Enable the @claude assistant workflow. Promote the quality charter.
6. **Quarterly:** Charter review. Maximum one clause change per quarter.

---

## Maintenance

- **Skills are standards-as-code.** New convention → update the skill → ship as a PR.
- **Sub-agent prompts are tunable.** If `reviewer` is too noisy, edit its prompt.
- **Stack guides are extensible.** Need Go or Rust? Create `tdd/stacks/go.md`.
- **Rules evolve.** Add new AI coding pitfalls as the team encounters them.

---

## Links

- [Anthropic docs](https://docs.claude.com) — Claude Code documentation
- [claude-code-action](https://github.com/anthropics/claude-code-action) — GitHub Action for PR review
- [Superpowers](https://github.com/obra/superpowers) — structured development plugin
- [MCP registry](https://mcp.so) — available MCP servers
- [Claude Code issues](https://github.com/anthropics/claude-code/issues) — bug reports and feature requests
