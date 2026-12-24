# Project file template

Keep the headings: the other skills look for them. Drop a section or a row that doesn't apply. Text in `<…>` is to be replaced.

````markdown
# Project file

What the flow skills need to know about this project and can't discover.

## Product

<Two or three sentences: what it is, who it serves, where its docs and decision records live.>

## Tracker

<Tool, workspace, team, project, issue id format, e.g. `ABC-123`. Or `Tracker: none`, and then drop the rest of this section except **Types, size and fields**, keeping only the sizes.>
<What every call must be scoped to.>

### Tracker access

<The server or command, and how to load it.>

| Verb | Tool | Notes |
|---|---|---|
| list | | Filters, pages, what the results leave out |
| search | | |
| read | | Whether it includes relations and comments |
| comments | | |
| create | | |
| set state | | |
| assign | | Whether it adds or replaces |
| edit | | Whether labels and lists are replaced as a whole |
| link | | |
| relate | | Relation types |
| comment | | Whether it can be edited or deleted later |
| list states | | |
| list labels | | |
| create label | | |
| list milestones | | |
| find user | | |
| archive | | |

| Field | Name in this tracker |
|---|---|
| state | |
| state category | Which values mean not started, in progress, completed, canceled |
| branch name | The branch the tracker suggests, or none |
| assignee | How to name the current user, and how to filter unassigned |
| due date | |
| milestone | |
| parent | |
| links | |
| last update | |
| blocked by / blocks | |
| priority | The values, highest first |

### Workflow states

| State | Means | Who moves an issue there |
|---|---|---|
| <default for new issues> | | `create-task` |
| <accepted, ready to plan> | | |
| <in progress> | | `plan-task`, once the plan is written |
| <in review> | A pull request is open | `update-task` |
| <done> | <what counts as done> | `update-task` |

<Backward moves, and after how long without activity an issue counts as stale.>
<When the tracker has only open and closed: which label, assignee or board column stands for each state above, and the exact call that sets it. Drop the states nothing stands for.>

### Types, size and fields

<How large work is split: parent issues, milestones. Issue types and title prefixes.>
<Sizes S, M, L, XL and which one means "split it".>
<What priority, risk, labels, estimate and assignee mean here, their defaults, and which fields stay empty.>

### Descriptions and comments

<The headings a description uses, how acceptance criteria are written, where notes for agents go.>
<Who reads the board, and the tone of comments.>

### Relations

<Which relations exist, and how a follow-up points to its origin.>

## Repositories

| Folder | Repository | Visibility | Base for new work | PRs target | Release flow |
|---|---|---|---|---|---|
| | | | | | none, or see below |

<Where the check commands are, if not in the repository's instructions. Extra checks before a feature PR.>

### Workspace layout

<Where branches are checked out, and the exact command that adds a worktree. Or: the current checkout.>

### Branches, commits and PR titles

<Branch pattern with an example. Commit style. Merge method for feature PRs. Whether branch names, titles or bodies carry the issue id.>

### What an agent must not run

- <Deploys, migrations, anything on shared or paid infrastructure>

### Sensitive material

- <What never reaches the repository, an issue or a pull request>
- <For a public repository: no private details. No issue ids or tracker links either, when its readers can't open the tracker>

## Release flow: <repository>

<Only when there is one: main branch, integration branch if any, and which of them new work is based on and when; release branch and tag names; versioning rule; version files and how they are updated; changelog format; commit messages, including the metadata commit; release checks and the environment they run in; PR title, label and merge method; tag message; publish workflow; any merge back.>

## Local working files

| Folder | Holds | Name |
|---|---|---|
| `.claude/plans/` | Plans | `<issue id>.md`; `<issue id>-<repository>.md` when an issue spans several |
| `.claude/reviews/` | Review guides | Same name as the plan |
| `.claude/prs/` | PR drafts | The head branch, with `/` replaced by `-`; prefixed with the repository when there are several |
````
