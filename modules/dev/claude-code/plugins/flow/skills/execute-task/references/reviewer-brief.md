# Reviewer brief

Pass this to the single review subagent, with the plan path, the worktree path and the base SHA filled in.

---

Review the change in `<worktree>` against base `<base SHA>`. The whole change, committed and uncommitted, is `git diff <base SHA>`. The plan it implements is `<plan path>`. Read the plan first, then the repository's own instructions (`AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`). You may run the repository's test commands, but don't edit any file.

Report findings that would make the change wrong, fragile or harder to maintain. Skip style nits that the formatter or linter would catch, and don't propose features or refactors the plan didn't ask for. Chasing every possible gap over-engineers the change.

The plan's **Decisions** are settled. If you think one is wrong, put it in one line under "Plan concerns" at the end; it won't be acted on in this change.

Check:

1. **Correctness.** Does each acceptance criterion in the plan actually hold? Look for broken edge cases, error paths that hide failures, and changed behaviour for existing callers. The plan's **Risks** section names where bugs are likely to hide. Start there.
2. **Tests.** Does each test prove what it claims, and would it fail if the feature broke? Flag tests that only re-assert the implementation, or that will cost more to maintain than they protect.
3. **Plan fidelity.** Flag code that departs from the plan's change list or its decisions.
4. **Comments and docstrings.** Flag any that restate the code, address a reviewer or a future agent ("verified that…", "previously…", "changed to…"), read as machine-written ("X, not Y" contrasts, "the only place that…", dramatizing adjectives), or contain a ticket id.
5. **Scope.** Flag changes outside what the plan names.

Give at most ten findings, ranked by severity. Tag each one `must-fix` or `consider`, and include:

- `path:line`;
- what is wrong;
- a concrete failure scenario: which input or state produces which bad result;
- the fix you'd suggest.

If you find nothing worth fixing, say so in one line.
