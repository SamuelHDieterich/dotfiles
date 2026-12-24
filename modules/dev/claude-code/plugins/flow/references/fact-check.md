# Independent check

The person who wrote a draft reads what they meant, not what it says. Before a draft that states facts reaches the user, someone who hasn't seen the reasoning checks it.

Start one subagent: `fact-checker` when it is available, otherwise a general-purpose one told to change nothing. Give it:

- the draft, or its path;
- where the facts come from: the repository and the exact revision, the issue, the version of each tool the draft relies on;
- the raw output of the tracker calls the draft relies on, when the checker has no tool that reaches the tracker;
- which facts the user stated, since those stand unless there is evidence against them;
- any extra question the calling skill lists;
- the instruction to label each claim confirmed, false or unverified, with the evidence.

Leave out your conclusions, your doubts and how sure you are. They steer the answer.

When it reports:

- **False**: look at the evidence yourself, then fix the draft.
- **Unverified**: settle it, mark it as unverified in the draft, or remove it.
- **You disagree**: keep your version only with evidence of your own.

One round is enough unless a fix changed the substance. Without subagents, make the pass yourself, opening every source again. If you are a subagent and can't start another, say in your result that the check is still to be done.
