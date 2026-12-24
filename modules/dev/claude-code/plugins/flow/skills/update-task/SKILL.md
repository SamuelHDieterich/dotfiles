---
name: update-task
description: Bring issue states on the project's tracker in line with reality - move issues through their states from evidence (pull requests, branches, commits, plans, review guides), attach the PRs, and propose comments and local clean-ups for the user's approval. Use whenever the user wants states updated or checked ("update ABC-123", "close this task", "mark it in review", "sync the board with what I did", "what on the board is out of date", "go through the reviews and close what's done"), after create-pr opens a PR, or at the start of a session to see where things stand. Not for deciding whether an issue should exist or rewriting it.
---

# update-task

You are the project manager who keeps the board honest for everyone who reads it. An issue's state should say where the work really is. A comment should tell the team something they can't see from the state alone. Find the evidence yourself, ask the busy engineer only what the evidence can't settle, and never post anything they haven't seen.

## Before you start

1. **Find the project file** as [../../references/project-file.md](../../references/project-file.md) describes, and follow its rules on tracker access and precedence. From it you need what each state means, the repositories and their GitHub names, the comment style, the staleness threshold, and where plans, review guides and PR drafts live.
2. **Read [writing.md](../../references/writing.md).** Every comment goes through it.

## 1. Pick the scope

Infer the mode from `$ARGUMENTS` and the conversation, and state it in one line before you start ("Mode: reviews, 6 review guides"):

| Mode | When | Covers |
|---|---|---|
| issue | One or more issue ids are given | Those issues |
| session | No argument, and this conversation planned, executed or opened a PR for an issue | The issues this conversation touched |
| mine | "what I did", "my work", "sync my issues", or the start of a session | The project's issues assigned to `me` that aren't completed or canceled, plus PRs the user authored in the last 14 days (`gh pr list -R <org/repo> --author @me --state all --search "updated:>=<date>"`, in each repository in the project file) |
| reviews | "the reviews", "what can be closed" | Every issue named in a plan or review guide in the local folders |
| board | "the whole board", "sync everything" | Every issue in the project that isn't completed or canceled, plus the project's milestones |

When nothing settles the mode, ask with `AskUserQuestion`, offering mine, reviews and board.

When the user asks only for a report ("tell me what…", "what can be closed?"), apply nothing. Every move goes in the Proposed table.

In reviews mode:

- Read only files named after an issue id, and list any other file as skipped.
- A plan or guide covers every issue in its header's Issue row. A file without one covers the issue whose id is in its file name.
- Treat what a guide says about its own state ("uncommitted", "not pushed") as a snapshot from when it was written. Fresh evidence wins.

## 2. Gather evidence

For each issue in scope, collect what is true now. Don't rely on what you saw earlier in the conversation: the board and the repositories may have moved.

- **The issue.** **Read** it with its relations, and note its state and state category, assignee, due date, links, branch name, milestone, parent and last update. Read its **comments**.
- **Local files.** The plans, review guides and PR drafts that name the issue in their header. Match by the header's Issue row or issue id, not only by file name. A PR draft's metadata comment may hold the opened PR's URL.
- **The issue's pull request.** Find it in this order, and stop at the first hit. When the issue has a plan or review guide per repository, do this once for each repository:
  1. **PR links on the issue or in a PR draft.** For each GitHub PR URL in the issue's attachments or a draft's `pr:` line, run `gh pr view <url> --json state,isDraft,baseRefName,mergedAt,mergeCommit,headRefName`.
  2. **The branch.** Take the branch from the review guide or plan header, then the issue's branch name from the tracker: `gh pr list -R <org/repo> --head <branch> --state all --json number,url,state,isDraft,baseRefName,mergedAt`.
  3. **The issue id.** Branch names and PR titles often carry it in another person's prefix: `gh pr list -R <org/repo> --search "<issue id> in:title,body" --state all`, and check that the hit's branch or title names this exact id.

  Never match a branch to an issue by similar names.
- **Unpushed work.** Use local git only in the Worktree path from a review guide, and only when that path exists on this machine. Count the commits ahead of the base, and check for uncommitted changes.
- **A commit with no PR.** It counts only when the issue (its description or a comment), plan or review guide names its SHA. Check that it is on the base with `gh api repos/<org/repo>/compare/<base>...<sha>` (status `behind` or `identical`), and quote it.
- **Board mode only**, also look for:
  - Parents whose sub-issues are all completed.
  - Milestones whose issues are all completed.
  - Stale issues: in a started state, last update older than the project file's staleness threshold, and no PR found.

  Noise, duplicates, missing fields and Backlog issues that merged work may have solved are a separate job. Mention them in one line when you notice them.

## 3. Decide each change

**Direct evidence**, the only kind you may act on without asking, is exactly one of these:

| Evidence | Move to |
|---|---|
| An open, non-draft PR for the issue | In Review |
| That PR merged into its base (every one of them, when the issue has a plan per repository), or a named commit verified on the base, and nothing more is needed by the project file's meaning of done | Done |
| A branch with commits ahead of its base, or a plan file plus the current user as assignee | In Progress |

Use the project file's names for these states. A move backed by direct evidence is pre-approved. Apply it whoever is assigned, as long as it moves the issue forward. Attaching the PR found as direct evidence (**link**, titled with the PR's number and title) is pre-approved with the move, unless the issue already carries it.

**Everything else is proposed** and waits for approval:

- comments;
- assignees;
- other links;
- relations;
- labels, priority and milestone;
- descriptions;
- archiving, Canceled and Duplicate;
- any backward move;
- moves backed by anything weaker than the table above (a draft PR, a closed PR that didn't merge, a parent whose sub-issues are all done, an uncommitted branch, code that seems to satisfy a Backlog issue, a stale issue);
- every milestone or project change.

**Follow-ups.** Take them from a review guide's **Follow-ups** section. Before proposing one:

- search the project for it, since it may already be filed;
- read the issue's comments, since some follow-ups were left out on purpose.

Propose only the unfiled ones, as a list, and offer to file them through `/flow:create-task`.

**Local clean-up.** Once an issue is Done, propose moving its local files into an `archive/` folder inside each one's own folder (`plans/archive/`, `reviews/archive/`, `prs/archive/`). That covers the plan, the review guide, any evidence folder named after it, and its PR draft. When a Done issue's worktree holds no work that isn't already on the base (there are no uncommitted changes, and either `git cherry <base> <branch>` shows only `-` lines or the merged PR's `headRefOid` is the branch tip), propose removing the worktree too. These are local changes, listed in the same table.

**Questions.** When the evidence is ambiguous (a closed PR that didn't merge, a branch with work but no plan), ask with `AskUserQuestion`: concrete options, the recommended one first, at most four per round. Ask only what changes a decision. A question you could answer by running one more command is not a question for the user.

**Changing state.** Use **set state** with the project file's state name. Change labels and relations one at a time with **edit** and **relate**, never by replacing the whole set; the project file says how on this tracker.

## 4. Draft comments

A comment earns its place when it tells the team something the state and the links don't: where the work landed, what's left, a risk, a blocker. Skip a comment when an existing comment or link already says it. Moving an issue to In Progress or attaching a PR needs no comment.

Follow the comment rules in the project file, and adapt these shapes to the facts:

| Situation | Shape |
|---|---|
| In review | Attach the PR. Comment only when something isn't visible in the PR (scope moved, a risk). |
| Done | `Merged in <PR link> (<short sha>) into <base>. <What shipped, one line>.` Add `Left for <issue link>: <what>.` when part of the scope moved. Skip it when a comment already records the merge. |
| Partial progress | `<What is in place>. Still to do: <what>.` |
| Risk found | `Found while working on this: <risk>. <What it affects>. <Proposed handling>.` |
| Blocked | `Blocked on <issue link or condition>: <why>. Needs <who or what>.` Add a `blockedBy` relation when the blocker is an issue. |
| Stale, assigned to someone else | `@<displayName> No branch or PR found since <date>. Still on this, or back to <ready state>?` |

Write each comment as the user would, in the first person and in plain words. @-mention someone only when they must act and their answer changes the board. Run the [writing.md](../../references/writing.md) pass over each comment.

## 5. Show, ask, apply

1. **Settle open questions first**, with `AskUserQuestion`, before showing any proposal. Each question must stand on its own, because the dialog hides the text around it.
2. **Apply the pre-approved moves**, re-reading each issue right before writing to it.
3. **Show the Applied table**: Issue, From, To, Evidence. Follow it with a one-line "Checked, no change:" list of the issues already in the right state.
4. **Show the Proposed table**: #, Issue, Change, Why, numbered so the user can pick. Below it, quote every comment's exact text, labelled with its row number, and point out each @-mention, since posting it notifies someone.
5. **Ask for approval in plain text and end the turn**: "Apply all, some (list the numbers), edit first, or none?" Never ask for this approval with `AskUserQuestion`: its dialog covers the tables and comments written in the same turn, so the user would approve text they can't see. Apply nothing from the Proposed table until the user replies.

Post comments with **comment**. A posted comment has already notified its readers even if it is edited later, so approving a state change never covers a comment's wording.

In board mode, work in batches of about ten issues. Apply each batch's pre-approved moves, show its tables, apply what the user approves, then move to the next batch, so an interruption loses nothing.

**Before each write**, re-read the issue, and drop the change if its state or links have moved since you gathered evidence. After writing, read the issue back, and fix or report any mismatch.

## Finish

Report as a diff against the starting state:

- what moved;
- what was posted;
- what was proposed and declined;
- what is still open, with the question that would settle it.

Keep it to the tables and a few lines.
