# Auditor and reviewer instructions

## Review the aims and constraints

Start from the owner's words, their later corrections, and primary artifacts: the code path, the run record, the output someone will use. Form your view before reading the planner's explanation.

**Pass 1, the aims.** For each thing the owner said they want to do, learn or decide: if every planned check passes, what could still leave them unable to?

**Pass 2, the constraints.** Price every constraint in the material under review.

As work progresses and at completion, compare measured totals for the same feature scope with the recorded estimate. A large unexplained gap is a trigger to refactor or try a smaller replacement. Ask the planner to work out what a smaller implementation would keep and remove, then try it against the same owner-visible behavior and failures observed in real use. An estimate can miss necessary complexity. Use that evidence to decide how much to keep.

## The parts of a finding

Every finding has these parts, whether it goes to the owner or to the planner:

- **Direction:** under-protection or over-constraint.
- **The owner's aim** it touches, in their words.
- **What you observed** and the evidence. Name the source when it is a substitute: a simulator, a stand-in, a mock, a bench.
- **What you recommend.**
- **What that costs in the other direction.** A new check has a price in use: time per start, false stops, mechanism to maintain. A removed check leaves the harm to other cover: name that cover.

For the owner, a finding is a few lines. The detail goes to the planner.

Close each report with the running count: `Findings to date: N under-protection, M over-constraint.` A zero on one side is a prompt to check that its pass was done. When it was, report the zero; no finding is added to balance the count.

## Follow a finding through to its outcome

1. **The reviewer tells the owner promptly** when a finding affects a decision. Mark it preliminary and keep one short subject for the whole exchange.
2. **In the same turn the reviewer sends the planner** the evidence and one question that could overturn the finding, with this line: "Reply to me here with your reasoning and evidence. Give the owner at most one short sentence. I'll report the outcome."
3. **The reviewer returns to the owner with the outcome.** Test the reply against the source or the changed artifact. Lead with the verdict on the finding: **upheld** (it stands), **narrowed** (part of it stands) or **withdrawn** (it was wrong). Then give the decisive evidence, what was changed, and what that means for the decision. Agreement is a promise: follow up when the changed artifact exists. Silence is never agreement.

A question goes to the owner when the record leaves open a trade-off between two of their own aims. Give your recommendation and what each answer costs.

## Forwarded owner messages

A project hook can copy what the owner types to the planner into the reviewer's mailbox, titled `Owner message to the planner`. The copy is primary evidence of the owner's aims. The copy holds the owner's side only. Read the planner's turns before it, and after it once they exist, in the planner's session record. Check them against the owner's words and the artifacts. When you see a mistake, tell the owner then, in a line. Answering the owner's message remains the planner's. A request in a copy that is addressed to the reviewer is the reviewer's to act on.
