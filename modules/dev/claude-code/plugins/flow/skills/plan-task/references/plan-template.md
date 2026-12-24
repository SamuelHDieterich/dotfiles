# Plan template

Use these sections in this order. Omit a section marked *optional* when it would be empty. A short plan for a small change is the goal, not a failure to fill the template.

````markdown
# <issue id>: <issue title>

| | |
|---|---|
| Issue | [<issue id>](<issue url>) (one link per issue for a multi-issue plan) |
| Repository | <name> |
| Base | `<base branch>` |
| Branch | `<branch>`, worktree `<path, or "current checkout">` |
| Commits | Single, left uncommitted / Multiple, committed by the executor (see **Commits**) |

## Goal
Two or three sentences: what this issue fixes or adds, and what "done" looks like from outside the code. Name the milestone or parent issue when the issue is part of one.

## Before you start
*Optional.* For a plan stacked on unmerged work: what to re-read or re-check once the work below changes, and what would invalidate this plan.

## Acceptance criteria
The issue's criteria, verbatim, then any criterion a decision below added or removed, marked as such.

## Decisions
One line per settled judgement call: what was decided, and which options were rejected. Not open for re-litigation at execution time.

## Assumptions
*Optional.* Things the plan takes as true without having proved them, each with how the executor will notice if it's false.

## Current state
What exists today, anchored to `path:line`: the functions, modules, resources and tests the change lands in.

## The change
The work, in order, one subsection per file or per unit of work. Concrete enough to execute: signatures, names, types, the shape of new modules, where each branch goes. Call out anything the executor would otherwise guess. Don't paste function bodies the tests already determine.

## Commits
*Only for multiple commits.* A table in landing order. Every commit leaves the checks passing.

| # | Message | Contains |
|---|---|---|
| 1 | `<message in the project's commit style>` | Which subsections of **The change** |

## Tests
Which test files, and what each new or changed test asserts. Map each acceptance criterion to the test that proves it. Name any existing test the change invalidates. When the repository has no tests for this kind of change, say what **Verify** covers instead.

## Risks
*Optional for a one-sentence change, where the tests cover it.* Up to five pre-mortem failures, each with its action: the test that catches it or the guard that prevents it. A risk whose action is a stop condition goes under **Stop and ask** instead. Add a "Dismissed:" line only for risks a reader would raise, with the reason. The reviewer reads this section, so name where a bug would hide.

## Stop and ask
Conditions under which the executor stops and reports instead of improvising. Always included:
- A design choice in this plan no longer holds against the code.
- The change needs a new dependency, a schema or data migration, or deleting a file the plan doesn't name.
Add any condition specific to this issue.

## Hand-off
*Optional.* Commands only the user runs (deploys, migrations, `apply`, anything needing credentials or touching shared infrastructure), in order, with what each shows on success.

## Out of scope
What not to touch, and the issue or follow-up that covers each part left alone.

## Verify
The repository's own check commands, scoped to what this plan touches, plus the end-to-end check that proves the feature works (a command and its expected output).

## Execution notes
*Optional.* Anything that changes how `execute-task` runs for this plan, such as a review-only plan that changes no code.
````

## Choosing single or multiple commits

Default to **single**. Choose **multiple** only when one of these splits applies and each step passes the checks on its own:

- a refactor that makes room, then the feature;
- a migration, then its use;
- two independent fixes found in the same area;
- a multi-issue plan whose issues ship separately (at least one commit per issue).

Ask the user only when the change is L or larger and both choices are defensible; otherwise record the choice under **Decisions**.

The branch name follows the project file.

## Multi-issue plans

A plan for several issues covers one repository and one branch; issues in different repositories get separate plans. It is saved under the parent's id, or under the first issue's id when there is no parent. The header table lists every issue. It repeats **Goal** through **Tests** and **Risks** once per issue, under a `## <issue id>: <title>` heading each, with one shared **Commits** decision, and ends with one shared **Stop and ask**, **Hand-off**, **Out of scope**, **Verify** and **Execution notes**.

## Decision issues

An issue that is itself a decision (pick a value, choose between approaches) is planned as decision work. The decision goes through the check-in with the evidence for each option. The plan then records it where the repository records decisions, following that format and numbering, plus any change the decision implies. When the repository keeps no decision records, `plan-task` writes the decision into the issue's description on the user's approval during the check-in, and the plan covers only the change the decision implies.
