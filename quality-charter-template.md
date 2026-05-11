# Engineering — Quality Charter

**Status:** [DRAFT — captured in team workshop on [date]]
**Owner:** [Name, Role]
**Last reviewed:** [date]
**Next review due:** [date + 90 days]

---

## The five clauses

1. **We test before we implement** for any change to production logic.
   The human writes the test; the AI implements. Exceptions: prototypes, configuration, UI-only changes (use Playwright at the right level).

2. **We never mock our own database**, internal services, mappers, or domain entities.
   We mock external HTTP, time, and randomness only. If a unit test would need to mock an internal collaborator to be useful, we switch to an integration test with real infrastructure.

3. **Our gates are**:
   - **Pre-commit:** format, lint, secrets scan, forbidden patterns. Fast and local.
   - **PR / CI:** build (warnings as errors), all unit + integration tests, coverage floor (line >=70%, branch >=60%), security scan, Playwright smoke.
   - **Code review:** AI reviewer posts advisory comments. Final approve/block is human.

4. **AI reviewer comments are advisory.**
   Final approval and merge are owned by a human reviewer. The AI reviewer is held to the same skills and CLAUDE.md as humans. We do not bypass it; we read it and act.

5. **We track these signals:**
   - **Escaped defect rate** (bugs found in prod / 1000 LOC merged). Monthly review.
   - **PR cycle time** (open to merge). Weekly.
   - **Integration test ratio** (integration tests / total tests). Per PR.
   - **Coverage** as a floor only, never a target.

   We do not chase: lines of code per developer, total test count, coverage as a target, or "AI usage percentage."

---

## How we use this charter

- Lives at the top of `CLAUDE.md`. Updated there when changed.
- Pinned in the team wiki as the quality reference.
- Re-read at the start of every retro for one quarter, then quarterly review.
- Maximum one clause change per quarter. If we want more, we are drifting toward documentation bloat — refuse.

## When this charter is violated

- A passing PR that violates a clause is a discussion in the next retro, not a punishment.
- The discussion has two questions: was the rule wrong, or was the application wrong?
- If the rule was wrong, we change it (subject to the one-clause-per-quarter limit).
- If the application was wrong, we add a check (skill update, CI gate, hook) so the next attempt is caught.

---

## Change log

| Date | Change | Approved by |
|------|--------|-------------|
| [date] | Initial charter, captured in team workshop | [name] |
