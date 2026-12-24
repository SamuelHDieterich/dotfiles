# Review guide template

The review guide is how a person reviews this work. They open it next to the diff, read it top to bottom, and should come away knowing what changed, where to look hard, and how to see it working. It reads like a good pull request description, written for the person reviewing the branch locally.

A reviewer reads it in under five minutes. A single-file fix fits on one screen. A large feature earns a diagram and a reading order, and nothing more.

Use these sections in this order. Omit a section marked *optional* when it would be empty.

````markdown
# <issue id>: <issue title>

| | |
|---|---|
| Issue | [<issue id>](<issue url>) |
| Repository | <name> |
| Branch | `<branch>` off `<base>` (`<base short sha>`) |
| Worktree | `<path>` |
| State | <N commits, not pushed / Uncommitted> |
| Checks | <✅ all passed / ⚠️ one line on what failed or didn't run> |

Suggested commit message:

```
<message in the project's commit style>
```

## Summary
Two to four sentences: what the change does, seen from outside the code, and why. Name the user-visible effect first. A measurement the plan asks the guide to state (a size, a timing, a count) goes here.

## How it works
*Optional.* Only when the change has a flow, a state machine, or several moving parts. Use a mermaid diagram or a short table rather than step-by-step prose.

## What changed
Grouped by topic when there are more than about six entries, in the order a reviewer should read them. One bullet per file: `path:line` and what changed there. Add sub-bullets when a file has several changes. Say why when it isn't obvious. Tests and docs go last.

## Commits
*Only for multiple commits.*

| # | Commit | Contains |
|---|---|---|
| 1 | `<short sha>` <message> | <what this commit holds> |

## Where to look closely
*Optional.* The spots where a bug would hide or a decision was made during execution: a tricky branch, a compatibility edge, a dependency's behaviour. One bullet each. End a bullet with a direct question when you need the reviewer's call ("Say if this belongs in this change."). Review findings left unfixed go here too, each with the reason.

## How to test
Commands the reviewer can paste, run from the worktree, each with a `# expected` comment. Start from the plan's **Verify**, rewriting any command that would change committed files into a safe form (a throwaway copy, a dry-run flag). You may add commands beyond the plan's, but only ones you ran. Start with the repository's checks, then the tests this change touches, then the end-to-end check: exercise the feature, or reproduce the bug, and show the expected output. Use one block when there are only a few commands. Split into those groups when there are more than about six.

After each block, one status line: `Ran: <result>` (e.g. `Ran: 214 passed`), `Not run: <why>`, or `Fails on base: <what>`.

## Deviations from the plan
*Optional.* Every place the code differs from the plan, and why.

## Hand-off
*Optional.* The plan's **Hand-off** steps, in order, with what each shows on success. None of them have been run.

## Follow-ups
*Optional.* Problems found outside this issue's scope, one line each, as candidates for new issues. Nothing has been filed.
````

## Rules for the header

- **Issue** links every issue the plan covers, one link each. Without an issue, write the plan's file name instead.
- **Suggested commit message** appears only for a single, uncommitted change. On a multi-commit branch the **Commits** table replaces it.
- **Worktree** is the checkout path, even when it isn't a separate worktree.
- **Checks** reports what actually ran in this session.
- Keep the header's field names and order. `update-task` and `create-pr` read them.
