# Release PR

A release PR takes `release/X.Y.Z` into the main branch and ships a version. The recipe for it lives in the release flow section of the project file, for that repository:

- the version files and how to update them;
- the changelog format;
- the commit messages;
- the release checks;
- the main branch, the PR title, label and merge method;
- the tag and the workflow that publishes it.

From `SKILL.md`, only "Before you start" items 1 and 2 apply in this mode. A release branch has no issue.

If the repository has no release flow there, stop and ask the user for one. Don't improvise a release.

The process has five steps. Nothing leaves this machine before step 4, and steps 4 and 5 each need the user's go-ahead.

```mermaid
flowchart LR
    A[1 release commits] --> B[2 checks] --> C[3 draft] -->|go-ahead| D[4 push + open PR] -->|checks green + go-ahead| E[5 merge + tag]
```

## 1. Prepare the release commits

When no release branch exists yet, cut one first from the branch that collects unreleased work: the integration branch, or the main branch when the recipe has none.

- Read the `## [Unreleased]` entries on that branch, propose `X.Y.Z` by the recipe's versioning rule with the entries that decide it, and confirm it with the user.
- Create the branch from that branch's remote tip, with `--no-track`, in the worktree the project file's workspace layout gives.

Work in the release branch's worktree, following the repository's own instructions. Run `git fetch origin --tags`, then compare the local branch with `origin/release/X.Y.Z`:

- **Behind**: fast-forward it.
- **Diverged**: stop.
- **No remote counterpart**: carry on, and tell the user.

1. **Version and previous release.** Take `X.Y.Z` from the branch name. Find the previous release tag with `git describe --tags --abbrev=0 --match 'v[0-9]*' --exclude '*rc*' origin/<main>`.
2. **Merged work.** List the PRs merged into the branch feature PRs target (the integration branch, the main branch, or the release branch itself) since the previous release, with `gh pr list -R <org/repo> --base <that branch> --state merged --json number,title,url,mergedAt`, then check `git log vPREV..HEAD --first-parent` for anything that reached the branch without a PR.
3. **Already prepared?** If the metadata commit is the branch tip (its subject matches the recipe's metadata message), skip to step 2. If it exists but other commits have landed after it, tell the user and ask how to proceed.
4. **Changelog and README.** Make the changelog and README commits the recipe describes, each as its own commit, only when needed. Every change a user would notice needs an entry, even inside a PR that already has one: a new dependency, a new network call, a changed default. A gap you find while writing the metadata commit goes into its own changelog commit before it.
5. **Metadata commit.** Make it exactly as the recipe describes, with today's date. After regenerating the lockfile with the tool the recipe names, check that the lockfile diff touches only the project's own version.

These are local commits on the release branch. The project file allows them there, and nothing is pushed until step 4.

## 2. Run the release checks

Run every release check from the recipe on the branch tip, in the environment the recipe names. Record each command and a one-line result, for the description's verification table.

- **A check fails**: stop and report. Never open a release PR on a failing check.
- **A check can't run** (a tool is missing): record it as not run, and raise it when you report this step. The user decides whether to release without it.

Any change to the release branch after this step re-runs this step and updates every SHA in the draft. That includes an amend for the user's wording edits.

## 3. Draft the description

Save the draft to the PR drafts folder as `release-X.Y.Z.md`, with the same metadata comment as a feature PR (title, base, head, labels, issue empty, pr empty). The title and label come from the recipe. Structure:

````markdown
<Product> X.Y.Z: <one paragraph: what users get, and what stays the same (schema version, unchanged commands)>.

Full list in [CHANGELOG.md](https://github.com/<org>/<repo>/blob/release/X.Y.Z/CHANGELOG.md#<anchor>).

| PR | Title |
|---|---|
| [#N](<url>) | <title> |

## <Theme> ([#N](<url>))

<The feature PR's description condensed to what a release reader needs: the usage block, the key behaviour in a few bullets, and a table if the PR had a central one.>

## Behaviour changes

| Before (vPREV) | Now (X.Y.Z) |
|---|---|
| <old behaviour> | <new behaviour> |

Unchanged: <the surfaces that behave exactly as before>.

## Release files

- `<short sha>`: <what that commit on the release branch changed>.

## Verification

All run on `<tip short sha>`.

| Check | Result |
|---|---|
| `<command>` | <result line> |

After merge, pushing the `vX.Y.Z` tag on `<main>` publishes the release.
````

- **Themes.** Write one `## <Theme>` section per PR, or group several small PRs that belong together.
- **Behaviour changes.** Anything an existing user would notice counts: a new dependency, a new network call, a changed default or exit code. Rename this section `## Breaking changes` when something breaks for users. When nothing at all changes for existing users, drop the table and keep only the "Unchanged:" line.
- **Usage blocks** quoted from a merged feature PR don't need re-running. Any output you show must be real.
- **Release files** lists every commit made on the release branch itself, outside feature PRs.
- **Hygiene.** Apply the project file's rules for this repository, even when a feature PR's draft broke them.

Run the [writing.md](../../../references/writing.md) pass. The PR table, the section headings and the bold lead on each bullet in a theme section are house format, so the pass leaves them alone.

Then show the user:

- the commits you made, as short SHA and message;
- the draft's path;
- the check results, with any check that didn't run;
- anything you weren't sure of.

Then stop.

## 4. Open the release PR, on the user's go-ahead

Ask with `AskUserQuestion`: "Push release/X.Y.Z and open the release PR?", offering "Push and open (Recommended)" and "Not yet". On the go-ahead:

1. Re-read the draft, since the user may have edited it. Run `gh pr list -R <org/repo> --head release/X.Y.Z --state open`. If a release PR already exists, update it with `gh pr edit` instead of creating one.
2. Push with `git push origin release/X.Y.Z`. Never force-push: a rejected push stops the flow.
3. Write the body without the metadata comment: `sed '1,/^-->$/d' <draft> > <scratch dir>/pr-body.md`.
4. Open the PR: `gh pr create -R <org/repo> --base <main> --head release/X.Y.Z --title "<title>" --body-file <scratch dir>/pr-body.md --label <label>`.
5. Record the URL in the draft's `pr:` line, and report it.
6. Watch the checks with `gh pr checks <number> -R <org/repo> --watch`, run in the background, and wait for it to finish without polling. If it exits saying no checks were reported yet, run the watch once more.

## 5. Merge and tag, after one confirmation

Once every check passes, show the exact commands, then ask once in plain text and end the turn. Don't ask with `AskUserQuestion` here: its dialog covers the commands written in the same turn. One go-ahead covers all of them:

```bash
gh pr merge <number> -R <org/repo> --<merge method from the recipe> --match-head-commit <tip sha>
git fetch origin --tags
git tag -a vX.Y.Z -m "<tag message from the recipe>" <merge commit sha>
git push origin vX.Y.Z
```

On the go-ahead, run them in order with these guards, and stop at the first one that fails:

1. **Before merging.** If a tag `vX.Y.Z` already exists, stop. Check locally with `git tag -l vX.Y.Z` and on the remote with `git ls-remote --tags origin vX.Y.Z`.
2. **After merging.** `gh pr view <number> -R <org/repo> --json state,mergeCommit` must show `MERGED` and a SHA. That SHA is the merge commit.
3. **Before tagging**, both checks must pass:
   - `git merge-base --is-ancestor <merge sha> origin/<main>`;
   - the version file the recipe names shows `X.Y.Z` at that commit (`git show <merge sha>:<version file>`).
4. **After the tag push**, find the publish run with `gh run list -R <org/repo> --workflow <release workflow> --branch vX.Y.Z --limit 1`. Watch it in the background with `gh run watch <id> -R <org/repo> --exit-status`, and report the result with the package and release links.

If the publish run fails, report the failing job and stop. Never delete or move a pushed tag without the user: the package index may already hold the version, and a published version can't be uploaded again.

When the recipe has an integration branch, finish by merging `main` back into it as the recipe describes. Draft that PR, show it, and open it on the user's go-ahead.

Then suggest `/flow:update-task` to close the release milestone.
