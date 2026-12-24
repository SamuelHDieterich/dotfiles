# Feature PR description

The description prepares someone to read the diff. After it, they know what problem existed, how the change solves it, and where to start reading. It never replaces the diff or lists it back.

Reviewers skip descriptions that look like work. The first screen has to show, at a glance, what is different now.

## Title

The project's commit style, naming the effect, short enough to read in a list (under about 70 characters). Add the issue id only when the project file says titles carry it.

## The shape

When the repository has a PR template, keep its headings exactly, leave out its checklist, and put the parts below under the headings where they fit. Without a template, use these headings. Only the opening is required. Drop any part, and any template section, that would say nothing. A part with no matching template heading becomes a `###` under the closest one.

### 1. Opening (no heading, or the template's first one)

One to three sentences for someone who has never seen this code: what was wrong or missing, for whom, and what happens now. No file names yet.

### 2. The change at a glance

Right after the opening, show the difference in the one form that makes it quickest to see:

| The change is about | Show |
|---|---|
| Behaviour or a bug | The same input before and after, with real output |
| A command, endpoint or option | How it is called, and what comes back |
| Order, branching or who calls whom | A small diagram of the new flow, marking what is new |
| The shape of data | A few real rows or fields, before and after |
| Speed or size | A short table of measurements, with how they were taken |
| Something visible on screen | Screenshots. Ask the user for them. |
| Structure, with no change in behaviour | The parts before and after, as a small diagram or tree |
| One obvious line | Nothing. The opening is enough. |

One picture is usually enough. Add a second only when it shows something the first can't.

### 3. How it works

The idea behind the solution, in the order a person would explain it at a whiteboard:

- why the problem happened, or what made it hard;
- the idea that solves it, in one sentence before any detail;
- what happens at the edges that a user could notice;
- why not the obvious alternative, when a reviewer would ask.

Define a domain term in a clause the first time it appears. Teach with the example from part 2 instead of starting another. Two or three short paragraphs cover most changes. Independent changes each get a `###` heading and their own few lines.

### 4. Where to start reading

Two to five stops, in reading order. Each is a link and what to look for there:

```markdown
1. [`clock.py` L41-L58](<permalink>): the new check. Everything else follows from it.
2. [`reader.py` L12-L20](<permalink>): the one caller that behaves differently.

The rest is mechanical: renamed imports, regenerated lockfile.
```

The diff already lists every file. Name only the ones that carry the change, and say in one line what the others are, so the reviewer knows what to skim.

### 5. Risk

A level (low, medium, high) and the reason in a sentence: what could break, and what stays as it was. Then a direct question, only if the reviewer's answer could change this pull request. Usually there is none.

### 6. Try it

The few commands that show the change working, each with its expected result as a trailing comment. Leave out what CI already runs, unless a check needs something special. When the description shows before and after results, say how to reproduce them, or name the test that does.

## Diagrams

Mermaid renders on GitHub. A diagram earns its place when the alternative is a paragraph the reader has to redraw in their head.

- Up to about eight nodes, one or two words each, plus short labels on the edges that need them.
- One idea per diagram. Left to right for a sequence, top to bottom for a hierarchy.
- Mark what is new or changed with a `:::new` class, and leave the rest unstyled so it reads in light and dark themes. A border colour is enough: `classDef new stroke:#2da44e,stroke-width:3px`.

## Length

Length follows how much there is to understand, not how many lines changed. A one-line fix with a subtle cause can need three paragraphs. A thousand-line rename needs two sentences.

A reviewer should finish the visible text in about two minutes. Move anything longer that is still worth keeping (full output, a measurement table, a migration walkthrough) into `<details><summary>What is inside</summary>`. If the text is still long, the change may be two pull requests: tell the user.

## Links

Link source lines with a permalink to the head commit, `https://github.com/<org>/<repo>/blob/<head sha>/<path>#L41-L58`. Branch links break when the branch is deleted. Link text is the last path component or two, plus the lines.

## The issue

Name it as the project file says: a title suffix, a closing line (`Closes #12`), or nothing when the repository's readers can't open the tracker. Name only this PR's own issue by id or URL, because a tracker integration can link and move every issue a PR mentions. Refer to a related one by its title.

## Before saving

Read it as a teammate who knows the project but not this work:

- After the first screen, could they say what changed and why they should care?
- Does each example use real data and real output: "now" from the head commit, "before" from the base commit?
- Is there a sentence that only repeats the diff? Cut it.

## Example: a small fix

The names and numbers in both examples are illustrative.

````markdown
Recordings that store time as a frame counter in a decimal column were read as if they were in seconds, so a 30-second recording was reported as 15 minutes.

| Time column | Before | Now |
|---|---|---|
| `0.0, 1.0, 2.0 …` (frame counter) | 900 s | 30 s |
| `0.00, 0.03, 0.07 …` (seconds) | 30 s | 30 s |

## How it works

The reader told the two apart by type alone: whole-number columns were frame counters and decimal columns were seconds. Some exporters write frame counters as decimals. It now looks at the values: a column of whole numbers that go up by one is a frame counter, whatever its type.

## Where to start reading

1. [`clock.py` L41-L58](https://github.com/<org>/<repo>/blob/<sha>/src/clock.py#L41-L58): the check on values.

## Risk

Low. Only decimal columns holding consecutive whole numbers change. Should a one-row column count as a frame counter? It is read as seconds today.
````

## Example: a feature with a flow

````markdown
You can now publish a report in the same command that creates it. A wrong key is caught in the first second, before the long run starts.

```bash
tool run input.csv --publish
```

```mermaid
flowchart LR
    K[check key]:::new -->|refused| X[stop]:::new
    K --> R[run] --> W[write report] --> P[publish]:::new
    classDef new stroke:#2da44e,stroke-width:3px
```

## How it works

Publishing needs a valid key, and a run can take an hour, so the key is checked first. The report is always written to disk before it is sent: if the server is down, the work is kept and `tool publish report.json` sends it later.

| Server answer | What the user sees |
|---|---|
| Key refused | Which key was used, and where to create a new one |
| No answer | One retry, then the path of the saved report |

## Where to start reading

1. [`publish.py`](https://github.com/<org>/<repo>/blob/<sha>/src/publish.py) (new): the checks and the retry.
2. [`cli.py` L75-L98](https://github.com/<org>/<repo>/blob/<sha>/src/cli.py#L75-L98): where the key check moves ahead of the run.

The rest is tests and the README.

## Risk

Medium. Without `--publish` nothing changes, but this is the first time the tool sends a credential. Please check that no error message can print the key.

## Try it

```bash
API_KEY=wrong tool run input.csv --publish   # stops at once, exit code 2
```
````
