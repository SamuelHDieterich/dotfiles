# Writing for people

Everything these skills hand to a person (issues, comments, plans, review guides, PR descriptions) gets one edit pass against this page before anyone sees it. The reader is a busy engineer who skims. Every sentence must carry a fact they need.

The skill's own templates win on structure. Their headings, bold labels and required tables stay as the template has them, and this page governs everything written inside them.

## Shape

- **Match length to the change.** A one-file fix gets a few lines. Don't grow a section because the template has room for it.
- **Lists for list-shaped content**: steps, files, cases, options. Prose for reasoning. When a sentence chains parallel cases with semicolons, make it a list.
- **A table only for a real comparison**: several items across the same two or more attributes, such as before/after, or option against cost. One column of facts is a list. Two rows are enough for a before/after or a contrast between cases; otherwise write a sentence.
- **A diagram for flow or structure** with branches or several stages (a pipeline, a state machine, who calls whom), when it reads faster than the prose would. Use mermaid `flowchart LR` and keep node labels to a few words, since long labels get truncated in the rendered shapes. Never draw one to decorate a section.
- **Show, don't characterize.** A real command with its real output beats "the output is clearer". Never fake an output, a screenshot or a number. Run the command, or leave the example out.
- Headings in sentence case. No emoji in headings. Bold at most one phrase per section, or none.
- Don't hard-wrap lines. Break where the meaning breaks, or let the editor wrap.

## Words

Cut or replace on sight:

- **Inflated words**: robust, comprehensive, seamless, leverage, pivotal, crucial, delve, meticulous, holistic, streamline, empower, cutting-edge, game-changer, landscape (as metaphor), testament to, underscores, showcase. Say the plain thing: use, full, important, careful.
- **Intensifiers and hedges**: genuinely, truly, actually (for emphasis), it's worth noting that, importantly, essentially, could potentially. Keep a qualifier only when it carries a real condition.
- **Throat-clearing and closers**: "This PR…", "In summary", "Overall", "Let's", "Here's the thing", "I hope this helps", "Happy to adjust". Start with the content, and stop when it ends.
- **Clarity swaps**: utilize → use, in order to → to, due to the fact that → because, serves as → is.

## Rhetorical tics

These read as machine-written. Rewrite each as the plain fact:

- **"X, not Y" contrasts**, joined ("is a deployment error, not a runtime condition") or split over two sentences ("The issue isn't speed. It's trust."). State the positive claim. The exception is a negation that lists a real constraint ("no dependencies, no network").
- **Significance framing**: "the one place that…", "the only thing…", "this is key", "a user can act on immediately". Drop the frame and keep the fact.
- **Dramatizing adjectives** in place of facts: "silently broken", "an honest result", "never registered". Say what happens: "returns the old value without an error", "missing from the registry".
- **Rule-of-three padding**: a triad where only one or two items are real.
- **Bold-lead sentences** (`**Speed.** It is faster…`) outside a list.
- **Em dashes**: at most one per page. Use a comma, a colon, parentheses or two sentences.
- **Rhetorical questions** as openers, and future-gazing closers ("this lays the groundwork for…").

## Facts

- State only what you checked. Mark what you couldn't check as unverified, or leave it out. A plausible guess written down reads exactly like a decision.
- Don't pad a gap with a reasonable-looking value (a threshold, a date, an owner, an estimate). Ask, or leave it visibly open.
- Write for the person reading this artifact. Leave out notes addressed to a reviewer or a future agent, the history of how you got here, and what an earlier draft of this text said. How the product behaved before the change is a fact the reader needs.
