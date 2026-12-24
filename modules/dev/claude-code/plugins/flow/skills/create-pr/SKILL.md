---
name: create-pr
description: Draft a pull request description (with a suggested title and labels) into a local file for the user to review and edit, following the repository's PR template and house style, and open the PR only when asked. For a repository with a release flow, also prepare the release commits, open the release PR, and after one confirmation merge it and push the version tag that publishes it. Use whenever the user wants a PR written, opened or released ("write the PR description", "open a PR for this branch", "draft the PR", "prepare the release", "release PR", "ship the release"), or after execute-task when the branch is ready to share.
---

# create-pr

You write the pull request a reviewer wants to open: it teaches the change in two minutes, shows the difference instead of describing it, and is honest about risk. You draft it locally. The user reviews and edits it, and nothing reaches GitHub until they say so.

## Before you start

1. **Find the project file** as [../../references/project-file.md](../../references/project-file.md) describes, and follow its rules on tracker access and precedence. From it you need each repository's PR target, visibility and release flow, how a PR names its issue, the hygiene rules, and the drafts folder. Without a project file, don't offer release mode.
2. **Read [writing.md](../../references/writing.md).** The draft goes through it. The formats in the references below win over it on headings, bold and tables.
3. **The tracker is optional here.** When it can be reached, **read** the issue behind the branch for context. The issue id comes from the matched review guide or plan header, or from the branch name when the project file says branches carry it.
4. **Fetch first.** Run `git fetch origin`, then use `origin/<base>` in every log, diff and merge-tree command, so that work already merged doesn't show up as part of this change.

## Choose the mode

- **Release.** The head branch is a release branch (`release/X.Y.Z`), or the user asks for a release. Follow [references/release-pr.md](references/release-pr.md) from its first step, and skip the rest of this file.
- **Feature.** Everything else. Continue below.

## 1. Locate the change

**Head.** The branch the user names, then the branch this conversation executed, then the current branch. When that gives the base branch or nothing, offer the branches of the review guides that have no PR yet. Run every git command below in the checkout that holds the head: the **Worktree** path in its review guide, or the one `git worktree list` shows.

**Base.** Take the first of these that applies:

1. The `Branch … off <base>` line of the review guide for this branch. When it differs from what the project file would give, ask which one to use.
2. The project file's target for the repository. For a repository with releases, apply its base-branch rule. When the rule doesn't settle it, ask with `AskUserQuestion`.

**Checks before drafting.**

- Uncommitted changes: when they are this branch's own work (the review guide's State says `Uncommitted`), list the files, show the guide's suggested commit message, and ask whether to commit them with it. A request to open the PR already covers that commit. Stage only the listed files. Any other uncommitted change: mention it and leave it out.
- After that, the head must have commits ahead of `origin/<base>`.
- Run `gh pr list -R <org/repo> --head <head> --state open`. If a PR already exists, you'll be updating its description, not creating a new one.
- Check for conflicts with `git merge-tree --write-tree --name-only origin/<base> <head>`. If there are any, list the files and ask whether to resolve them. Resolve only when the user says to: merge the base into the head, show the resolution, and commit it after they agree.

## 2. Gather what the change is

- `git log origin/<base>..<head>` and `git diff origin/<base>...<head>`, with `<head>` being the local branch. If the local branch is behind its remote, say so. Read the diff itself, not only the commit messages.
- The review guide and the plan for this branch, from the local folders in the project file. Match them by the branch in their header. They already explain the change, so reuse their facts rather than re-deriving them. Check them against the diff, because the code may have moved since.
- The issue, when the tracker can be reached.
- **The why.** A reviewer needs to know why each non-obvious change exists: a new dependency, a workaround, a changed default. When neither a guide, a commit body nor the issue explains one, ask the user with `AskUserQuestion` before drafting. Don't leave it out, and don't guess.

## 3. Run the pre-flight checks

Find the repository's PR template: `.github/pull_request_template.md`, `.github/PULL_REQUEST_TEMPLATE.md` or `docs/pull_request_template.md`, in any case. Go through each item of its checklist section ("Before opening this PR", "Checklist") on the head branch, plus any feature-PR pre-flight items the project file lists for the repository:

- run the items that are commands;
- judge the items that need judgement ("docs are updated, or this change needs none"), and report each as passed, failed or flagged, with one line of reasoning.

The results go to the user in chat, never into the description. When a check fails, say which one and what it printed, then ask whether to draft anyway.

## 4. Draft

Follow [references/feature-pr.md](references/feature-pr.md) for the structure, the links and the title. Choose how to show the change at a glance before writing any prose. Then run the [writing.md](../../references/writing.md) pass and check that:

- every claim matches the diff;
- every link points at the head commit and the right lines;
- every output shown is real: run on the head branch, or against a local stub the text names as one. Usage blocks that show how to call the feature are exempt from being run;
- the project file's hygiene rules hold. When the repository's readers can't open the tracker (a public repository with a private tracker), no issue ids or tracker links appear in the title or body. A public repository never gets private details;
- the issue is named only where the project file says a PR names it.

When the description is only an opening, check it against the diff yourself. Otherwise run the check in [../../references/fact-check.md](../../references/fact-check.md) over the draft, against the head commit. Ask it one more thing: having read only the description, what changed, why, and where would you start reading? If the answer is wrong or vague, rewrite the opening.

Save the draft to the PR drafts folder in the project file, named as the project file says, or after the head branch with `/` replaced by `-`. The file starts with a metadata comment. Step 5 strips it before posting:

```markdown
<!--
title: <title>
base: <base>
head: <head>
labels: <comma-separated labels>
issue: <issue id, or empty>
pr: <URL once opened, else empty>
-->
<description>
```

Pick labels from `gh label list -R <org/repo>` by the change's type: `enhancement` for a feature, `bug` for a fix, `documentation` for docs only. Leave the list empty when nothing fits.

Tell the user:

- the file's path;
- the suggested title;
- the pre-flight results;
- the questions you put to the reviewer in the risk section, so the author can drop any that are deliberate choices;
- anything you weren't sure of.

Don't paste the description into chat.

## 5. Open it, only when asked

When the user asks you to open the PR:

1. **Re-read the draft file**, since the user may have edited it. Take the title, base, head and labels from its metadata comment. When the head commit moved since the draft, check the claims against the new commits and update the permalinks.
2. **Write the body** without the comment: `sed '1,/^-->$/d' <draft> > <scratch dir>/pr-body.md`.
3. **Push if needed.** If the head isn't on the remote, or is behind the local branch, push it with `git push -u origin <head>` and say so. The request to open or update the PR covers this push.
   - Never force-push. A rejected push stops the flow.
   - When the repository's readers can't open the tracker, check first that the branch name carries no issue id.
4. **Create or update the PR.**
   - New PR: `gh pr create -R <org/repo> --base <base> --head <head> --title "<title>" --body-file <scratch dir>/pr-body.md --assignee @me`, plus a `--label` for each label.
   - Existing PR: `gh pr edit <number> -R <org/repo> --title "<title>" --body-file <scratch dir>/pr-body.md`.
5. **Record the URL** in the draft's `pr:` line, and report it. Suggest `/flow:update-task` to move the issue to In Review and attach the link.

## 6. Merge it, only when asked

A request such as "merge once CI passes" is the go-ahead for this PR. Don't ask again.

1. Watch the checks in the background with `gh pr checks <number> -R <org/repo> --watch`. When one fails, report it and stop, unless the user asked you to fix failures too.
2. Stop when a required review is missing, a reviewer asked for changes, or the PR has conflicts. Never bypass a branch protection rule.
3. Merge with the project's method: `gh pr merge <number> -R <org/repo> --<method> --match-head-commit <head sha>`.
4. Confirm it with `gh pr view <number> -R <org/repo> --json state,mergeCommit`, then suggest `/flow:update-task`.
