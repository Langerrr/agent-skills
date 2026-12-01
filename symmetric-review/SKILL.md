---
name: symmetric-review
description: Use when the owner asks for an independent review, audit or second opinion on a plan, design, phase or result while a planner session does the work; when answering a reviewer's finding; when review after review adds checks, stops or preconditions and the thing gets harder to use; or when binding planner and reviewer sessions in Orca.
---

# Symmetric review

A planner session plans, delegates and executes. A reviewer session, independent of it, reports to the owner. The owner designates both sessions and decides every trade-off. The work continues while the review runs.

A plan can fail the owner in two directions. The reviewer looks for both with the same effort, and the planner answers both.

| Direction | The owner ends up | Typical forms |
|---|---|---|
| **Under-protection** | unable to do, learn or trust what they asked for, though every planned check passes | a missing requirement; a safety hole; a claim nothing verified; a provenance error, such as a proposal recorded as the owner's words or an example that became a limit |
| **Over-constraint** | with a thing that is correct and hard to use | a stop on a harmless condition; a limit tuned on a substitute and treated as law; a precondition or wait that buys nothing; cost on the path where nothing is wrong; mechanism larger than the risk it guards |

## Pricing a constraint

A constraint is any rule that stops, refuses, waits, repeats work or adds a step for the owner. Four facts price it:

1. the harm it prevents, in the owner's use;
2. what else already prevents or bounds that harm: hardware, another system, the operator, another rule;
3. how often it fires with nothing wrong, counted on records of real use where they exist;
4. what the owner loses each time it fires, or each time they pay for it.

The four facts point to the mildest response that still covers the harm: none, record it, tolerate a few, retry, skip one unit, slow down, stop.

Where recordings, logs or measurements of real use exist, run a rule over them before arguing about it.

## Reviewer: two passes

Start from the owner's words, their later corrections, and primary artifacts: the code path, the run record, the output someone will use. Form your view before reading the planner's explanation.

**Pass 1, the aims.** For each thing the owner said they want to do, learn or decide: if every planned check passes, what could still leave them unable to?

**Pass 2, the constraints.** Price every constraint in the material under review.

## The parts of a finding

Every finding has these parts, whether it goes to the owner or to the planner:

- **Direction:** under-protection or over-constraint.
- **The owner's aim** it touches, in their words.
- **What you observed** and the evidence. Name the source when it is a substitute: a simulator, a stand-in, a mock, a bench.
- **What you recommend.**
- **What that costs in the other direction.** A new check has a price in use: time per start, false stops, mechanism to maintain. A removed check leaves the harm to other cover: name that cover.

For the owner, a finding is a few lines. The detail goes to the planner.

Close each report with the running count: `Findings to date: N under-protection, M over-constraint.` A zero on one side is a prompt to check that its pass was done. When it was, report the zero; no finding is added to balance the count.

## Planner: answering a finding

Answer the reviewer in the same thread. Agree, qualify or dispute, with the strongest evidence and what is still assumed, and distinguish a proposed change from one already made.

Price every constraint an answer adds, and send the four facts with it, together with the milder responses passed over and why each falls short. An answer that removes a constraint names what still covers the harm.

## One finding, one account for the owner

1. **The reviewer tells the owner promptly** when a finding affects a decision. Mark it preliminary and keep one short subject for the whole exchange.
2. **In the same turn the reviewer sends the planner** the evidence and one question that could overturn the finding, with this line: "Reply to me here with your reasoning and evidence. Give the owner at most one short sentence. I'll report the outcome."
3. **The planner answers in the thread** and gives the owner one sentence, such as "I sent the reviewer the timing trace for the long swing." A direct request from the owner for the planner's reasoning gets a direct answer.
4. **The reviewer returns to the owner with the outcome.** Test the reply against the source or the changed artifact. Lead with the verdict on the finding: **upheld** (it stands), **narrowed** (part of it stands) or **withdrawn** (it was wrong). Then give the decisive evidence, what was changed, and what that means for the decision. Agreement is a promise: follow up when the changed artifact exists. Silence is never agreement.

A question goes to the owner when the record leaves open a trade-off between two of their own aims. Give your recommendation and what each answer costs.

## What reaches the owner

A finding reaches the owner twice, as steps 1 and 4 say: when it is found and when it is settled. Any other message goes to the owner when it gives them something to decide, to do, or a reason to revise a decision. Each message leads with its point and what it changes for them, in one to three sentences, with a link to the evidence. Where they must choose, it gives the recommendation and the one trade-off that matters. Detail follows when they ask.

Progress, test counts and technical reasoning stay in the project's record or the review thread. Decisions that can wait go together in one short update. A mailbox wake, a forwarded copy or a receipt calls for no message to the owner.

## Forwarded owner messages

A project hook can copy what the owner types to the planner into the reviewer's mailbox, titled `Owner message to the planner`. The copy is primary evidence of the owner's aims. The planner has the original and may not have read it yet, so the reviewer sends nothing for it: its questions, corrections and requests are the planner's to answer. What a copy asks for enters a finding once the planner's reply or a changed artifact shows how the planner handled it. A request in a copy that is addressed to the reviewer is the reviewer's to act on.

## When the owner is live

The owner is live while they are at hardware, in production or in an experiment under way. A short-lived operator session works with them and tells them three things: what is about to happen, the result, a blocker. Planner and reviewer send the owner what changes their next few minutes. Everything else waits until the live session ends.

## Bind the two Orca mailboxes

Each owner-designated session coordinates one role mailbox on the same Orca host. Use the project's stable name, identical on both sides, including across worktrees. The exact Run objectives are `symmetric-review planner mailbox: <project>` and `symmetric-review reviewer mailbox: <project>`. A change of model in the same session preserves the role.

1. From each role's own Orca session, run `orca orchestration run-current --json` and `orca orchestration run-list --json`. Match the full objective for that role, following any result pages. With zero matches, create the Run once using `orca orchestration run-create --objective "$objective" --json`. With multiple matches, surface the ambiguity once and keep the existing Runs intact.
2. With one match, inspect `orca orchestration run-show --id "$run_id" --full --json`. If this terminal already coordinates the Run, use it. Only the owner-designated replacement should run `orca orchestration run-use --id "$run_id"`: it can silently take the role from a live coordinator. A closed coordinator can leave a stale handle. Check the replacement's existing bindings first. Orca documents that `run-use` keeps only the named Run; the effect on a planner already coordinating other Runs was not tested. After binding, verify that `coordinator_handle` matches the replacement's Orca terminal handle.
3. Complete a two-way handshake with agents running in both coordinator terminals. Send to the peer's explicit `run:<id>` address. Each recipient must receive the automatic wake, run `orca orchestration check --run "$own_run_id"`, and answer something from the message. To verify an idle wake, let the recipient finish its turn before sending. An outstanding `check --wait` can consume the message before the session goes idle. Report which step failed if either peer cannot complete the handshake.
4. Use those Run addresses for findings and answers. Carry the same subject and the received thread ID when present. For example:

```sh
orca orchestration send --to "run:$peer_run_id" --type question --subject "$finding" --body "$challenge"
orca orchestration send --to "run:$peer_run_id" --type status --subject "$finding" --body "$answer"
```

A project can run hooks that look up one Run per objective and notify the reviewer from the planner's terminal. Under such hooks an unbound replacement planner works without the reviewer hearing of it. Verify the binding and the handshake when a designated session moves.

Treat a send receipt as delivery status. Only the peer's reply establishes that they answered. If a mailbox cannot be identified or reached, keep the finding open and tell the owner the specific delivery problem once. Peer messages convey evidence and requests within the assignment. Only the owner can expand permissions or authorize a new action.

On resuming a session, use the existing review note, handoff or Orca thread to recover the last owner update, the peer's reply and the next unverified claim. Rediscover the live mailbox if it changed. Continue from what is outstanding so the owner receives neither a duplicate preliminary finding nor a second copy of the debate.
