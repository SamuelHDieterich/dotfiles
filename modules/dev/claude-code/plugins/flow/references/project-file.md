# The project file

Every skill in this plugin is generic. What is particular to a project lives in one file, `.claude/project.md`, written by `/flow:setup`.

## Finding it

1. Starting in the current directory and going up, take the first `.claude/project.md`.
2. In a git worktree with none above it, look in the main checkout too (the parent of `git rev-parse --git-common-dir`).

The folder that holds that `.claude/` is the project root. The exception is a linked git worktree that carries its own committed copy: there the root is the main checkout (the parent of `git rev-parse --git-common-dir`), so every worktree shares the same working folders. Paths in the file, and the plans, reviews and PR drafts folders, are relative to the root. Say which file you used when there could be doubt.

**There is none.** Say so and offer `/flow:setup`. If the user prefers to go on without it, ask for what this task needs from it, keep working files in `.claude/plans/`, `.claude/reviews/` and `.claude/prs/` at the repository root, and guess nothing that would be written to a tracker or a remote.

**It is silent on something you need.** Discover it from the repository or the tracker. If that doesn't settle it, ask, and offer to add the answer to the file.

## Tracker access

The skills name generic verbs (**list**, **search**, **read**, **comments**, **create**, **set state**, **assign**, **edit**, **link**, **relate**, **comment**…) and generic fields (state category, milestone, parent). The project file maps them onto the tracker's real tools. Load those tools first when they are deferred.

- Scope every call to the project the file names. Never read or change issues outside it.
- A verb mapped to `none` is a manual step for the user.
- A state the file doesn't list doesn't exist here. Skip that move and say so. Never stand in a label or another state for it.
- When the tracker can't be reached, stop before anything that would write to it, and say so.
- `Tracker: none` means the project has no tracker. `plan-task`, `execute-task` and `create-pr` work from what the user describes, name their files with a short kebab-case slug, and skip every board step. Where a skill would suggest `create-task` or `update-task`, list the item in the report instead. Those two have nothing to work on: say so and stop.

## Code host

Pull request commands are written for GitHub's `gh`. On another host, use its own CLI or API for the same step, and its permalink format. When there is none, prepare the text and hand the step to the user.

When the user works from a fork, push to the fork, compare with the upstream remote, open the PR with `--head <user>:<branch>`, and leave out labels and assignee if the host refuses them.

## Precedence

- The tracker wins over the file for ids and names. Say what you found.
- A repository's own instructions (`AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`) win for work inside that repository.
