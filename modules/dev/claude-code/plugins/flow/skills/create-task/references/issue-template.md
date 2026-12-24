# Issue description templates

The fallback shapes for an issue description. When the project file describes a house style (heading names, how criteria are written), it wins, and these fill only what it leaves open.

Bold pseudo-headings, so the description reads the same in the tracker's editor and through its API. The pseudo-headings and the `**Risk:**` line are structure: the writing pass leaves their bold alone, and `plan-task` and `update-task` look for them. Omit any section that would be empty, except **Acceptance criteria**.

Cite checked code as `path:line` inside **Why** or **What happens**. URLs the user gave go on the issue as links, so they aren't repeated here.

When the issue is a follow-up of another issue, open with `Follow-up of <issue id>.` on its own line.

Agent-facing detail goes last, under **Agent notes**. Use the collapsible form the tracker supports, as the project file shows, or a plain heading:

```markdown
**Agent notes**
- <hint for whoever plans or implements this>
```

## Feature

```markdown
**Why**
One to three sentences: the problem or the value, for whom.

**Scope**
- In: what this issue delivers
- Out: what it deliberately leaves to another issue (link it when one exists)

**Acceptance criteria**
- [ ] Given <state>, when <action>, then <observable result>
- [ ] <rule that always holds>

**Open questions**
- <question the plan must settle, with the options known so far>

**Risk:** <level>. <one-line reason>
```

## Bug

```markdown
**What happens**
Current behaviour, with the exact error or output when there is one. Steps or a command to reproduce it.

**Expected**
What should happen instead.

**Unchanged**
Behaviour the fix must keep, so the fix doesn't break a neighbouring case.

**Acceptance criteria**
- [ ] <the reproduction above now gives the expected result>
- [ ] <the unchanged behaviour still holds>

**Open questions**
- <e.g. the cause, if not yet known>

**Risk:** <level>. <one-line reason>
```

Write **Cause** (with `path:line`) only when you confirmed it. Otherwise list the cause under **Open questions**.

## Chore

```markdown
**Why**
One or two sentences.

**Acceptance criteria**
- [ ] <observable end state>

**Risk:** <level>. <one-line reason>
```

## Parent issue with sub-issues

The parent's description holds **Why**, **Scope** and the acceptance criteria that only make sense for the whole, plus an `Order:` line naming the sub-issues in the order they should land (`Order: storage, then API`). Each sub-issue carries its own criteria for its own slice.
