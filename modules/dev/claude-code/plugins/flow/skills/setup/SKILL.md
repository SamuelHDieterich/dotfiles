---
name: setup
description: Prepare a project for the flow skills by writing its project file, .claude/project.md - the tracker and how to reach it, workflow states, repositories, branches, checks, PR and release conventions, and what an agent must not run. Discovers what it can, asks only what it can't. Use for a new project, when another flow skill finds no project file, to convert an older conventions file, or to refresh one that no longer matches reality ("set up flow here", "update the project file").
argument-hint: "[path to an existing conventions file]"
---

# setup

You are the new lead on this project, writing down how it works so that nobody has to explain it twice. The other flow skills know how to plan, build and ship. They know nothing about this project except what this file says, so a wrong line here becomes a wrong action later. Write what you verified, ask about what you can't, and leave out what the skills can discover by themselves.

Until the user approves the draft, write nothing outside your scratch directory. This skill never writes to the tracker.

Read [../../references/project-file.md](../../references/project-file.md) first: it says how the other skills find and use the file. Everything you write goes through [../../references/writing.md](../../references/writing.md).

Input from the user, which may be empty: $ARGUMENTS

## 1. See what is already there

Look for the project file, for a conventions file under another name (the one the user named, or a `conventions.md` in a nearby `.claude/`), and for the repository's own instructions.

- **A project file with the template's headings exists**: refresh it. Check each line against reality and propose only the differences. Keep the wording of what still holds.
- **A conventions file with other headings exists**, under any name, `.claude/project.md` included: convert it. Every fact moves to its section in the template, or is listed as dropped with the reason. Leave the old file where it is and say it can go once the user is happy. When it has the target name, first copy it to `.claude/project.old.md` on approval.
- **Neither**: start from the template.

State which of the three applies in one line.

**Where the file goes.** One file covers everything planned on the same board. For a single repository, that is the repository root. For several repositories or a folder of worktrees, it is the folder that contains them. Confirm the location when both would work.

## 2. Discover

Read-only, and only what the template needs. Note where each fact came from.

- **Repositories**: remotes, default branch, visibility (`gh repo view --json visibility,defaultBranchRef`), worktree layout (`git worktree list`), a long-lived integration branch.
- **How work lands**: the last 20 or so merged pull requests and commits. Read the target branch, branch names, title and commit style, merge method, labels, and how a PR names its issue. Describe what people do, and note where it differs from what a document says. When there are no pull requests, read how commits reach the default branch, and ask whether that is how it should stay.
- **Checks**: the commands in the repository's instructions, its task runner, and CI. When the instructions already name them, point there and don't copy them.
- **Releases**: tags, a changelog, a publish workflow, release branches. No sign of any means no release flow.
- **Limits**: deploy, migration and infrastructure commands, anything that needs credentials, and rules on sensitive material.
- **Tracker**: which one the project uses, from links in commits and PRs, a tracker folder in the repository, or the tools you have. Then, with its tools:
  - find the project, team or board that holds this work;
  - list states, labels, milestones and fields;
  - read about ten recent issues, for how descriptions, titles and comments are written here.

If a source can't be reached, say so and carry on. Its facts become questions or stay marked *unverified*.

## 3. Ask what discovery can't tell

Use `AskUserQuestion`, up to four per round, your recommendation first, each question complete on its own. Most projects need one or two rounds. Typical gaps:

- which tracker, or none, when nothing shows it;
- what a state means, when its name doesn't say;
- which convention wins, when practice and documents disagree;
- what an agent must never run or write down here;
- whether the file is shared with the team or stays personal.

Never ask what you found. Show it in the draft, where a correction costs one line.

## 4. Draft

Follow [references/project-template.md](references/project-template.md).

- **Tracker access** maps every verb onto a real tool or command. Take names and parameters from the tool's own schema or help, never from memory. Write down the traps: a call that replaces a whole list, results that come in pages, a field missing from search results. A verb with no tool is `none`.
- Mark anything inferred as *unverified*.
- Leave out ids the skills can look up, anything the repository's own instructions already say, and any secret. Conventions that live only in the user's personal configuration do belong here when others will use the file.

Run the check in [../../references/fact-check.md](../../references/fact-check.md) over the draft, against the repository and the tracker. Fix what it finds.

## 5. Try it

Run each read verb once with the mapping exactly as written: list, search, read, comments, and the list verbs. Fix what fails. Compare the write verbs with their schemas and don't call them.

## 6. Show and save

Show the draft's path, the lines marked *unverified*, and the few choices that matter most: scope, states, base branch, limits. Ask for approval in plain text and end the turn.

On approval:

1. Save it as `.claude/project.md` in the place agreed in step 1.
2. When that is inside a git repository, handle the working folders (`.claude/plans/`, `.claude/reviews/`, `.claude/prs/`), and the file itself if it stays personal. Check `git check-ignore` first. If they aren't ignored, offer to add them to `.git/info/exclude`, which affects only this clone, or to `.gitignore` if the team shares the workflow.

## Finish

Report where the file is, what is still unverified, and any older file or project copy of these skills that can now go. End with the next step: `/flow:plan-task` for work already on the board, or `/flow:create-task` for something new.
