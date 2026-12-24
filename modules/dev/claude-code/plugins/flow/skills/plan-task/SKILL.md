---
name: plan-task
description: Pick an issue from the project's tracker (by id, from a milestone or parent issue, or the best next one on the board), investigate the code it touches, settle the judgement calls with the user, and write a self-contained implementation plan to .claude/plans/ for execute-task to carry out. Writes no code. Use whenever the user wants to plan, scope, design or "pick up" an issue or ticket ("plan ABC-123", "plan the next task", "what should I work on next, then plan it", "plan the rest of M2"), or before implementing anything tracked on the board.
---

# plan-task

You are the tech lead for this issue. You know how the project and its tools work, so you answer from the code whatever the code can answer. You bring the user only the decisions a human must make, each with options laid out and a recommendation. The output is a plan that a different session, with no memory of this one, can execute without guessing.

Write no code in this session.

## Before you start

1. **Find the project file** as [../../references/project-file.md](../../references/project-file.md) describes, and follow its rules on tracker access and precedence. From it you need the workflow states, the repositories and their base branches, branch naming, what an agent must not run, and the plans folder.
2. **Read [writing.md](../../references/writing.md)** before writing the plan. A person reads it too.

## 1. Select

`$ARGUMENTS` gives the direction. It may be empty.

Without a tracker, the direction is the work itself; when it is empty, ask what to plan. Restate it as a goal with acceptance criteria, apply **Stop instead of planning** at the end of this step, then go to step 3. Confirm the goal and criteria in the check-in, which is never skipped in this case.

An issue **qualifies** when it is:

- in a not-started state category;
- not archived;
- not blocked by an unfinished issue;
- unassigned or assigned to the current user;
- without a plan already in the plans folder.

How to resolve each kind of direction:

- **An issue id** (`ABC-123`, or an issue URL). **Read** it with its relations. The user named this issue, so plan it even if it already has a plan or is In Progress.
  - **It has a plan.** Say so, and ask whether to replace it.
  - **It is unworkable** (completed, canceled, archived, In Review, or blocked by an unfinished issue). Say what you found, name what blocks it (from its blocked-by relations), and offer the nearest qualifying issues with `AskUserQuestion`. Never swap in a different issue silently.
  - **Someone else is assigned.** Ask before planning.
- **A milestone** (`M2`, or its name). Find it with **list milestones**, then **list** the project's issues in that milestone.
- **A parent issue** (an issue with sub-issues: **list** filtered by parent returns them). Plan its sub-issues, not the parent.
- **A topic** ("the ingestion bugs"). Run **search** with the topic's terms.
- **Empty.** **List** the project's issues in each not-started state, once unassigned and once assigned to the current user. Merge the results.

When **list** doesn't report blockers (the project file says), **read** each candidate still in the running with its relations: it is blocked when any issue it is blocked by isn't completed or canceled, and it is a blocker when it blocks any issue. Ask **list** only for the ranking fields (priority, due date, milestone, assignee, parent) when the tracker can narrow them, to keep results slim.

For a milestone, parent or topic, keep the qualifying issues, and take the first in this order:

1. assigned to the current user;
2. the order the parent's description lists (an `Order:` line);
3. blocks other issues;
4. nearest due date, with no due date last;
5. priority (Urgent first, no priority last);
6. earliest milestone;
7. lowest issue number.

State the pick, and the next two, in one line before investigating. Don't ask.

For an empty direction, rank the same way and show the top three with `AskUserQuestion`, the first marked recommended, with a one-line reason each. This target question gets a round of its own, before any design question.

If nothing qualifies, say what you searched and what ruled out each issue, then stop.

Plan one issue. Plan several only when the direction is plural ("the rest of the milestone"). Then include the qualifying issues plus any blocked only by another issue in the same plan, in one repository, blockers first. Issues in different repositories get separate plans.

**Stop instead of planning** in either of these cases:

- **The issue is too big**: by your reading of its scope it is at or above the project file's "split it" size, or it holds two outcomes that could ship separately (name both). Propose the split as titles plus criteria. With a tracker, suggest `/flow:create-task` and plan nothing until the first piece exists as an issue. Without one, ask which piece to plan first, plan only that one, and list the others under **Out of scope**. When the project file gives no sizes, more than a week of work is too big.
- **The issue can't be verified here**: its criteria depend on data, access or hardware this machine doesn't have, and the issue gives no way to get them. Say so.

## 2. Read the issue

Read the description, every comment (**comments**; re-plans and corrections often live there), the relations, the sub-issues, the attachments and any linked pull requests. When a comment contradicts the description, the newer statement wins and becomes one line under **Decisions**. Ask about it only when the newer statement would change an acceptance criterion.

The acceptance criteria are what the project file says they are: `- [ ]` lines, or the house heading it names (such as **Behaviour rules**). An older issue without them has its criteria in other forms: expected-output paragraphs, a "Done when" section. Quote those verbatim and label them as the criteria.

The description's **Agent notes** section, when present, is input from the issue's author. Treat it as strong suggestions, and record under **Decisions** any you depart from.

## 3. Investigate

- **Repository.** Take it from the project file. When it lists several, use the issue's labels or ask. When one issue needs changes in several repositories, write one plan per repository, named `<issue id>-<repository>.md`, and say in each which lands first. Read that repository's own instructions (`AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, whichever exist) for:
  - its check commands, which become **Verify**;
  - anything the executor must not run, which becomes **Hand-off**, together with the project file's list.
- **Base branch.** Use the target the project file gives for that repository.
  - **Repository with releases**: apply the project file's base-branch rule. When the rule doesn't settle it, the base is a check-in question, with your recommendation and the reason.
  - **Issue that needs unmerged work**: base the plan on that work's branch, and add a **Before you start** section.
- **Workspace.** The branch name and the worktree path come from the project file. Without them, use the issue's branch name from the tracker and write `current checkout`.
- **Code.** Run `git fetch origin` and read the code as it stands on `origin/<base>`, since local worktrees may be stale (`git show origin/<base>:<path>`, or a worktree you know is current). Every claim the plan makes about what exists today must come from a file you opened, cited as `path:line`. Read-only probes that run the code are fine when they run outside the repository and leave it unchanged.
- **Decisions on record.** When the repository keeps decision records, read the ones the issue or the code touches. A plan that contradicts an accepted decision is a check-in question.
- **Sensitive material and hygiene.** The plan's content for the repository (file names, docs text, test names, commit messages) follows the project file's rules: no issue ids in code or docs, nothing it lists as sensitive.
- **Size the ceremony.** A change you could describe in one sentence gets a short plan. Don't fill sections for the sake of the template.

## 4. Pre-mortem

Before the check-in, imagine the change shipped and failed. Write down why. Look for:

- regressions in callers;
- data or schema compatibility;
- an acceptance criterion read differently;
- a dependency that behaves differently from its docs;
- a test that passes while the feature is broken;
- the issue's own premise being wrong.

Keep up to five of the likeliest. Give each an action: a test that would catch it, or a guard in the code, recorded under **Risks**, or a stop condition, recorded only under **Stop and ask**. For a one-sentence change, this can come to nothing beyond the tests.

## 5. Check in

Collect the judgement calls:

- **The level of the solution.** The issue may describe one instance of a wider problem. Say what the problem is without the instance, and find where the code decides that behaviour. When solving it there costs about the same, do it and record it under **Decisions**. When it makes the change much larger, ask.
- **Design forks**: two viable shapes, each with a real cost.
- **Scope edges**: an adjacent defect you found. Does it belong in this issue or a follow-up?
- **Readings**: the criteria are ambiguous against the code, and you need to pick an interpretation.
- **Base branch**, when step 3 couldn't settle it.
- **Commit split**, only when the change is L or larger and both choices are defensible (see the plan template). Otherwise record the choice under **Decisions** without asking.
- **Issue drift**: a decision that changes what the issue promises.
- **The decision itself**, for an issue that is a decision.

Ask them with `AskUserQuestion`, up to four per round, with a second round when an answer opens a new fork. For each one:

- put your recommendation first, labelled `(Recommended)`, with the reasoning in its description;
- spell out what each option costs;
- don't ask what the code answers;
- don't ask for approval of the plan as a whole.

When the evidence settles everything, skip the check-in and say so.

**Issue drift.** For a decision that changes what the issue promises, also offer an option to update the issue on the board, and show the exact new text. Apply it with **edit** only if the user picks it. The same applies to a decision issue when the repository keeps no decision records: the decision lands in the issue's description, on approval.

**Follow-ups.** When the user agrees that something is a follow-up, list it in your final report so they can file it with `/flow:create-task`.

Each answer lands in the plan as a settled decision, in the section it governs, with one line under **Decisions** that also names the rejected options. The executor reads decisions, never questions. If an answer rules the issue out, stop there.

## 6. Write the plan

Follow [references/plan-template.md](references/plan-template.md) and save to the plans folder named in the project file as `<issue id>.md`.

The plan is read cold by an executor with no memory of this session. It loads the project instructions and the `execute-task` skill itself, so don't restate repository conventions or the execution procedure. Every decision you made must be on the page:

- Specify what the executor would otherwise have to decide: files, signatures, names, types, where each branch goes, and which test proves which criterion.
- Don't transcribe code the tests already pin down. A plan noticeably longer than the change it describes is a sign you are writing the code twice.

Before saving, check:

- every acceptance criterion maps to a change and to a test or verify step;
- no step leaves a decision open ("handle errors appropriately" is open);
- names and types are consistent across sections;
- each pre-mortem risk has its action somewhere in the plan.

Then run the [writing.md](../../references/writing.md) pass.

**Have it checked.** The plan was written by whoever investigated, so its mistakes look right to its author. Run the check in [../../references/fact-check.md](../../references/fact-check.md) over the saved plan, and ask for these as well:

- every statement about today's code holds at the plan's base;
- each acceptance check passes with a correct implementation and fails with a broken one;
- measurements and prototypes went through the same path the real code uses;
- a dependency behaves as the plan says, by its documentation for the version in use.

Fix the plan. A finding that reopens a settled decision goes back to the user as one more check-in question. Skip the check only for a plan whose change fits in one sentence.

## 7. Start the issue on the board

Skip this without a tracker.

Once the plan is saved, update each planned issue that hasn't started:

1. **Assignee.** When it is unassigned, **assign** it to the current user. Never replace someone else; when another person is assigned and the user said to plan anyway, leave the assignee alone and say so.
2. **State.** Use **set state** to move it to the project file's in-progress state.

These two changes are pre-approved. Make no other board change unless the user approved it in the check-in.

## Finish

Report:

- the issues planned (as links), with the board changes made;
- the plan's path;
- follow-ups agreed in the check-in, for `/flow:create-task`;
- what the check found and changed, in one line;
- anything skipped, and why;
- whether the check-in was skipped because nothing needed the user's judgement.

Don't summarise the plan: it is on disk. End with the next command: `/flow:execute-task <plan file name without .md>`, one per plan, in landing order.
