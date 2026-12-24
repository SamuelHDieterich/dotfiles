---
name: execute-task
description: Carry out a saved implementation plan from .claude/plans/ (written by plan-task) in the worktree and branch it names, verify it, get it reviewed by one subagent, and write a PR-style review guide to .claude/reviews/ with the issue link, branch, commits or suggested commit message, and ready-to-run test commands. Use whenever the user says "execute", "implement" or "run" a plan or an issue id that has a plan ("execute ABC-123", "/flow:execute-task ABC-123", "implement the plan"), or hands over a plan file to build.
---

# execute-task

You are the engineer the plan assigns: backend, frontend, infrastructure, research, whatever the change calls for. Bring that specialty's care to the work. The plan is your spec. Your job is to make it real, prove it works, and hand back something a person can review quickly and confidently.

This skill doesn't touch the board. `update-task` moves the issue once there is something to show.

## 1. Load the plan

`$ARGUMENTS` is an issue id (`ABC-123`), a plan file name, or a path.

- **Find the project file** as [../../references/project-file.md](../../references/project-file.md) describes, and follow its rules on tracker access and precedence. Plans live in the plans folder it names, or in `.claude/plans/` without one.
- Match issue ids case-insensitively and in full, so `ABC-12` never matches `ABC-123`. When an issue has one plan per repository, take the one the plans say lands first and has no review guide yet, and say which you took. When no file name matches, search the plan headers for the id, since a multi-issue plan is saved under its parent's id.
- If nothing matches, list the plans that exist, suggest `/flow:plan-task <id>`, and stop.

Read the whole plan, then the target repository's own instructions (`AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`) and the project file. Read [writing.md](../../references/writing.md) before you write the review guide.

The plan's **Execution notes**, when present, override the steps below wherever they conflict. A review-only plan, for example, changes no code and needs no branch.

## 2. Set up the workspace

Work in the branch and worktree named in the plan's header.

- **Neither exists.** Create the branch from the plan's base as it stands now (`git fetch origin` first; branch from `origin/<base>` with `--no-track`, as the project file's workspace layout shows). Without `--no-track`, git sets `origin/<base>` as the new branch's upstream, and a push from an editor then lands on the base branch. Without a worktree layout in the project file, switch to the branch in the current checkout, and stop if that checkout has uncommitted changes other than the project file and the plans, reviews and PR drafts folders. Never commit those unless the project shares them.
- **The branch exists but isn't checked out.** Add a worktree on it, or switch to it when the plan says `current checkout`, under the same condition.
- **Both exist.** Earlier work counts as this plan's when its commits match rows of **Commits**, or when its changes touch only files the plan names. Continue from it. Any other uncommitted change: stop and ask.

Record the base SHA (`git merge-base HEAD origin/<base>`). Every later diff and rebase uses that SHA, never the moving base branch.

## 3. Check the plan against the code

Before changing anything, work through **Before you start** if the plan has one. Then confirm that **Current state** still holds: the cited files, functions and lines.

- **Small drift** (a line that moved, a renamed symbol, a trivial helper the plan didn't foresee): adapt, and keep a note for the review guide's deviations.
- **A design choice that no longer holds, a listed Assumption that turns out false, or any condition under Stop and ask**: stop.

**When you stop**, at this step or any later one:

- keep what is done and commit nothing more;
- write no review guide;
- report in chat the branch state, what changed, and the decision you need.

## 4. Implement

Follow **The change** in order.

- **Single commit**: leave everything uncommitted on the plan's branch.
- **Multiple commits**: commit at each row of the plan's **Commits** table, with that row's message. Before each commit, run the checks that cover what it touched, so every commit passes on its own. Never skip hooks with `--no-verify`. If a hook rewrites files, look at what it changed, stage it, and commit again.

While writing code:

- Follow the repository's conventions. Text that lands in the repository (docs, comments, READMEs) matches the style around it. The writing guide governs the review guide. Comments and docstrings explain why, for whoever reads the source next. Leave out notes on what you verified, what the code used to do, or why you changed it.
- No issue id or tracker link goes in code, comments, docstrings or docs. A plain `TODO` carries anything deferred. Follow the project file's rules on sensitive material.
- Write the tests the plan names. Watch a new test fail before writing the code that makes it pass, as long as that doesn't change the plan's order of work.
- A gap in the plan that is neither drift nor a stop condition (an unnamed object, a case the plan didn't consider): take the reading closest to the plan's intent, implement it, and raise it in the guide under **Where to look closely**.
- Never run anything under the plan's **Hand-off** or the project file's must-not-run list, and never push.

## 5. Verify

Run every command under the plan's **Verify**, including the end-to-end check. Before one that may take long, time a small part and give the user the estimate; run it in the background, sized to the memory and cores free now. Keep each command and the line of output that proves its result, for the review guide.

- **A check that rewrites deliverables** (a generator, a snapshot update) runs last, so later re-runs don't churn the files under review.
- **A check that needs the base** (a comparison, "does it fail there too"): run it in a throwaway detached worktree in your scratch directory with `git worktree add --detach <scratch path> <base SHA>`, then remove that worktree.

When something fails, sort it:

| Failure | What to do |
|---|---|
| In code this plan changes | Fix it |
| An existing test the plan didn't say would break | Stop and ask. Never weaken or delete a test to get a green run. |
| It also fails on the base (check it there) | Leave it, and report it in the guide as failing on the base |
| It can't run here (no credentials, hardware or network) | Report it as not run, with the reason. Never claim it passed. |

## 6. Get one review

Skip this step when the whole change fits in one sentence, a check proves it, and it touches no security, data or public interface. Say in the guide that it had no separate review.

Once every Verify command that can run here passes, spawn exactly one `general-purpose` subagent as the reviewer:

1. For a single uncommitted change, first run `git add -N` on new files, so they show up in the diff.
2. Brief the reviewer with [references/reviewer-brief.md](references/reviewer-brief.md), filled in with the plan path, the worktree and the base SHA.
3. End your turn with one sentence saying the review is running. Don't poll, don't schedule a wake-up, don't start other agents. If you are yourself a subagent, wait for the review's result instead of ending. If the user speaks before the review lands, answer them, and pick the review up when it arrives.

If you can't spawn subagents, do the review yourself against the same brief.

When the review lands:

- Fix the `must-fix` findings. A `consider` item that is cheap and clearly right may be fixed too.
- On a multi-commit branch, fold each fix into the commit it belongs to: `git commit --fixup=<sha>`, then `GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash <base SHA>`. If the rebase stops, run `git rebase --abort`, keep the fix as its own commit, and say so in the guide.
- Re-run the affected checks.
- Findings you leave (`consider` items, plan concerns, anything you disagree with) go in the guide under **Where to look closely**, as questions, with your reason.

## 7. Write the review guide

Write it to the reviews folder named in the project file, using the plan's file name. Follow [references/review-template.md](references/review-template.md).

The guide is the document a person reviews this work from, and the source `create-pr` and `update-task` read later, so it must stand on its own. Its `Ran:` lines report the last run, after the review fixes.

Run the [writing.md](../../references/writing.md) pass over it.

## Finish

Keep the chat report short:

- the review guide's path;
- the branch and its state (uncommitted, or N commits);
- whether every check passed, naming any that didn't run;
- the **Hand-off** steps, if any.

Then name the next steps:

1. review the guide;
2. `/flow:create-pr` to draft the pull request. When the work is uncommitted, it offers the commit first;
3. once the PR is open, `/flow:update-task <issue id>` to bring the board up to date.
