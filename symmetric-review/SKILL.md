---
name: symmetric-review
description: Use when the owner asks for an independent review, audit or second opinion on a plan, design, phase or result while a planner session does the work; when answering a reviewer's finding; when review after review adds checks, stops or preconditions and the thing gets harder to use; or when binding planner and reviewer sessions in Orca.
---

# Symmetric review

A planner session plans, delegates and executes. A reviewer session, independent of it, reports to the owner. The owner designates both sessions and decides every trade-off. The work continues while the review runs.

Read the guide for the role the owner assigned you.

- [Planner instructions](planner.md) cover the estimate before code changes, implementation and replies to findings.
- [Auditor and reviewer instructions](reviewer.md) cover independent assessment, comparison with the estimate and reporting the outcome.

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

## What reaches the owner

Before telling the owner what it has noticed, the reviewer tests it against the source: the code, the record, the planner's own message. What survives goes to the owner in one to three sentences, and the reviewer follows up when it is settled. Any other message goes to the owner when it gives them something to decide, to do, or a reason to revise a decision. Each message leads with its point and what it changes for them, in one to three sentences, with a link to the evidence. Where they must choose, it gives the recommendation and the one trade-off that matters. Detail follows when they ask.

Progress, test counts and technical reasoning stay in the project's record or the review thread. Decisions that can wait go together in one short update. A mailbox wake, a forwarded copy or a receipt calls for no message to the owner.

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
