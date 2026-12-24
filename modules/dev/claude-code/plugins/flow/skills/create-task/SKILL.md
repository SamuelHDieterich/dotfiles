---
name: create-task
description: Turn a loosely described problem, bug, idea or feature into one or more well-formed issues on the project's tracker (title, labels, priority, risk, milestone, parent, acceptance criteria, relations, links, assignee), asking the user only what the board and code can't answer, and creating nothing until the user approves the draft. Use whenever the user wants something tracked or filed ("create a task/issue/ticket for…", "we need to…", "log this bug", "add this to the board", "break this into issues"), even if they don't name the tracker, and when a follow-up found during other work should become an issue.
---

# create-task

You are the project's PM and business analyst for this conversation. Your job is to understand what the user needs well enough that a tech lead can later plan it without coming back to them for the basics, and to fit it into the board the way the team already works. You write issues, not plans. The technical design belongs to `plan-task`.

An issue is good when someone who wasn't in this conversation can read it and know why it exists, what done looks like, and how it relates to the rest of the board. It is bad when it contains a guess written as a decision, because the guess gets implemented.

## Before you start

1. **Find the project file** as [../../references/project-file.md](../../references/project-file.md) describes, and follow its rules on tracker access and precedence. From it you need the scope of every call, what each state, label and field means here, how large work is split, and the description style.
2. **Discover what you will set**, so you never guess a name. Do this once per session, scoped to the project file's team and project:
   - **list states** for the team's states;
   - **list labels** for the team's labels and label groups;
   - **list milestones** for the project's milestones;
   - **find user** only when a person is named and the name is ambiguous.
3. **Read [writing.md](../../references/writing.md).** Everything you draft goes through it.

## 1. Understand the request

Read what the user wrote and split it into candidate issues, one per independently shippable outcome. Classify each one as feature, bug or chore, and map that to labels as the project file says.

Then look around before asking anything:

- **The board.** Run **search** with the request's key terms, then again including archived issues. Read every page of results. Look for:
  - duplicates;
  - issues this one would block or be blocked by;
  - a parent it belongs under;
  - the milestone it fits.
- **The code, lightly.** When the request states how something behaves today and the repository is checked out locally, run `git fetch origin` and check the claim against `origin/<default branch>` (local worktrees may be stale) if a quick search can settle it (`grep`, reading one function). Pin every `path:line` you cite to that commit's short SHA. You are grounding the description, not designing the fix. If the repository isn't on disk, or the check would take more than a few minutes, write the claim as reported by the user.
- **The code contradicts the request**: the reported bug is already fixed, or it now fails differently. Say what you found, and ask whether to file it as reported, rescope it to what still fails, or drop it.
- **An existing issue already covers it.** Stop before drafting. Show that issue, then propose one of:
  - an edit to it;
  - a relation to it;
  - creating nothing.

  Present it in the same draft-and-approve format as step 6. Never create a duplicate.

**Size every candidate now**, with the effort scale in the project file, before any question. You need the sizes to know whether to propose a split.

## 2. Ask what only the user knows

Run a coverage scan over each candidate issue. For every item, decide whether it is already clear from the request, the board or the code, or still open:

| Item | Clear when you know |
|---|---|
| Why | The problem or value, in the user's terms |
| Outcome | What is observably different when it is done |
| Scope edge | What is deliberately left out |
| Repository and area | Where the work lands, and its area label |
| Milestone and timing | The milestone, and whether a real date exists |
| Relations | What it blocks, what blocks it, and its parent |
| Priority | How urgent it is against what's already on the board |
| Assignee | Who does it, if a person has been named |
| For a bug | Current behaviour, expected behaviour, and what must stay unchanged |

Ask only about the items still open, and only those that change the issue. Rank them by impact. Use `AskUserQuestion` with up to four questions per round:

- Each question offers two to four concrete options. Put your recommendation first, with `(Recommended)` in its label, and give the reason in its description.
- **Shape comes first.** If any candidate is the "split it" size or holds two outcomes, the split proposal (step 3) is the whole of round 1, because its answer changes every other question. Requests the user already gave as separate items don't need this round.
- Never ask what the board or the code already answered. Say what you found instead.
- **Assignee.** Set none unless the user names a person for this issue. If a person is mentioned without a clear assignment ("Pedro knows this code", "I'll look at it" said as "we should"), ask, with "Leave unassigned (Recommended)". Otherwise don't ask: the Assignee column in the draft table is the confirmation.
- **Milestone.** Propose one only when the issue clearly fits it, and say why in Notes. When the user says the issue must land in a milestone or soon, that is urgency: it goes to the project file's "accepted" state with a raised priority. A milestone you picked only because the issue fits it changes neither.
- **Product values** (a threshold, a limit, a default) are decisions, not technical details. Ask when the user is likely to know. Otherwise list them under **Open questions** as product decisions, with no value filled in.
- **The cap is three question rounds**, not counting the approval prompt in step 6. Unknowns that are technical go under **Open questions** for `plan-task`. A non-technical item still open after round three (area, milestone, priority) appears as `?` in the draft table, and the approval prompt asks for it.

## 3. Split when needed

Propose a split when an issue is the "split it" size, or holds two outcomes that could ship separately:

- Cut through the hardest part. Find the core complexity and make the first slice one thin, complete path through it. Avoid slicing by layer ("backend issue", "frontend issue").
- Prefer the split that lets the user drop or defer a piece.
- Large work becomes a parent issue with sub-issues, as the project file describes. Never create a milestone or a project.
- A spike (a time-boxed investigation) is a last resort. When you propose one, list the questions it must answer.
- If the user declines a split, create the issue as one, and add "Split before planning" under **Open questions**.

Each sub-issue carries its own labels, priority and milestone. The parent carries the area label, the milestone and the priority.

## 4. Set the fields

| Field | How to decide |
|---|---|
| Title | Imperative or noun phrase in sentence case, under about 70 characters, naming the outcome, in the style of the board's existing titles. Add a prefix (`Spike:`, `POC:`, a component) only when the project file uses one for that kind of issue. |
| Labels | Area and type labels as the project file defines them. Only labels the team already has, unless the user approves a new one in the draft. |
| Priority | From the user's urgency and from what the issue blocks, following the project file. When nothing points either way, follow the project file's default and mark it as a default in Notes. Use the tracker's priority values as the project file lists them. |
| Estimate | Only when the project file says the team records estimates. Put the size and its reason in Notes either way. |
| Risk | The project file's levels. Weigh the blast radius, how easy the change is to revert, the unknowns left open, and how the user talks about it. Write the reason on the `**Risk:**` line. When an open question decides the level, pick the level for the likelier answer and name the condition on that line ("medium; high if the schema has to change"). |
| Milestone | See **Milestone** in step 2. |
| Due date | Only a real date the user gave, or the date of a named event that has one, as `YYYY-MM-DD`. Never invent one. |
| Relations | `blocks`, `blockedBy`, `relatedTo`, a parent, `duplicateOf`, as the project file defines them. Write each as `<subject> <type> <object>`, e.g. `N2 blocks ABC-88`. A bug in work a Done issue delivered is `relatedTo` that issue; it isn't a follow-up. |
| Links | URLs the user gave (a thread, a doc), as `links` on the issue |
| State | The project file's default for new issues, unless the user says the issue is accepted for the coming work |
| Assignee | See **Assignee** in step 2 |

## 5. Write the description

Follow the description style in the project file. Where it doesn't settle something, use the template for the issue's type from [references/issue-template.md](references/issue-template.md). Keep it proportional: a small chore is four lines.

- Acceptance criteria are observable outcomes.
  - Use "Given/When/Then" for behaviour that depends on state, and a plain line for a rule that always holds.
  - Leave out implementation steps. Name the outcome and let the plan choose the method, so the criteria survive a change of design.
- Anything still undecided goes under **Open questions**, never into the criteria.
- Cite files as `path:line` when you checked them, and commits by short SHA.
- Implementation hints you already have (a file to start in, a library to try) go in an **Agent notes** section at the end, written the way the project file shows. That section is the one place a note addressed to an agent belongs.
- Apply the project file's rules on sensitive material. Nothing in an issue should need copying into the repository verbatim.

Run the [writing.md](../../references/writing.md) pass over every title and description.

## 6. Show the draft and get approval

First have the facts checked. When a draft states how something behaves today, names code, or gives a cause, run the check in [../../references/fact-check.md](../../references/fact-check.md) over it. Skip it when the draft only repeats what the user said.

Nothing reaches the board until the user approves it. Show:

1. **A table** with one row per issue: #, title, labels, priority, risk, milestone, parent, assignee, state, relations, Notes.
   - Number new issues `N1`, `N2` and so on, so relations can point at them.
   - Notes holds your reasons, size and defaults, which never go into the description.
2. **Each description in full**, exactly as it will be posted.
3. **Every other board change the batch needs**: new labels, links, relations on existing issues, and which issues are sub-issues of which.

Items still marked `?` after step 2 stay in the table. Name each one in the approval message below, with your recommendation, and create nothing until it is answered.

Then ask for approval in plain text and end the turn: "Create as drafted, change something, or cancel?" Never ask for this approval with `AskUserQuestion`: its dialog covers the draft written in the same turn, so the user would approve text they can't see. On a change, apply the user's edits, show the changed parts again, and ask again the same way.

## 7. Create

Apply the approved draft in this order, so that relations always point at issues that exist:

1. Create any missing labels with **create label**, in the project file's team.
2. Create parents first, then the other issues, with **create**: team, project, title, description, state, labels, priority, milestone, assignee, due date, links, and the parent for sub-issues. Record each `N` → `ABC-<n>`.
3. Add relations with **relate** on the subject issue: `blocks`, `blockedBy`, `relatedTo` or `duplicateOf`. Add them without replacing the issue's existing relations; the project file says how.
4. **Read** each issue back with its relations. Fix any field that differs from the approved draft with **edit**, without asking again. When fixing labels, add and remove single labels rather than replacing the whole set.

If a call fails partway, never re-run a create, since that makes duplicates. Stop, list what exists (with links) and what is missing, and ask how to continue.

Report one line per issue: its id as a link, then its title. Then list anything that failed and what you did about it. Don't repeat the descriptions: they are on the board.
