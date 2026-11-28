---
name: intent-audit
description: Coordinate the owner-designated planner and Codex as independent auditor in Orca when the owner asks to audit intent drift, challenge a locally optimal plan, or respond to an audit finding. The auditor owns both owner updates. The planner replies in detail to the auditor and gives the owner one short sentence.
---

# Independent intent audit

The owner chooses the planner session and can change its model between phases. That session plans, delegates and executes. Codex audits against the owner's intent and reports directly to the owner. The owner decides tradeoffs. An audit runs alongside the work and creates no approval gate. Follow an explicit reassignment from the owner.

## Codex — establish the question independently

Start with the owner's words, later corrections, and primary artifacts such as the code path, run record or output a downstream user will actually consume. Form an initial assessment before reading the planner's explanation. Ask yourself: **If every planned check passes, what might the owner still be unable to do, learn or decide?** Look especially for examples that became limits, proposals attributed to the owner, and earlier corrections applied to only one instance of a recurring problem.

When framing an open question with the owner, briefly surface the unstated assumption, the missing information most likely to change the answer, and the common mistake in framing that question. Ask the single question that would most improve the decision if the record leaves it open. Respect choices the owner deliberately left for an experiment.

## One finding, one owner-facing account

1. **Codex tells the owner promptly** when a material divergence affects a decision. Mark it preliminary. Name the owner's aim, the observed discrepancy, its consequence and the specific evidence. Use a short subject throughout the exchange.
2. **In the same turn, Codex challenges the designated planner directly.** Send the evidence and a focused question that could overturn the finding. Include this routing instruction in every challenge: “Reply to me here with your reasoning and evidence. Give the owner at most one short sentence acknowledging this exchange. I’ll report the outcome.” The owner sees the concern before the agents settle it.
3. **The planner answers Codex in the same thread.** Agree, qualify or dispute the claim. Cite the strongest evidence, identify what is still assumed, and distinguish a proposed change from one already made. In the owner-facing chat, use a single sentence such as “I sent Codex the timing trace for the long swing.” Leave the finding, argument and resolution for Codex to report. Continue ordinary project updates on other work. If the owner directly requests your reasoning, answer their request.
4. **Codex returns to the owner with the outcome.** Test the reply against the source or changed artifact. Lead with **upheld**, **narrowed** or **withdrawn**, give the decisive evidence, and state what changed for the project decision. Summarize only what is new. If a correction is promised, distinguish agreement from verification and follow up when the relevant artifact is available. If evidence or a reply is unavailable, say what remains open. Silence is never agreement.

## Bind the two Orca mailboxes

Each owner-designated session coordinates one role mailbox on the same Orca host. Use the project's stable name, identical on both sides, including across worktrees. The exact Run objectives are `intent-audit planner mailbox: <project>` and `intent-audit auditor mailbox: <project>`. For arms-amr, substitute `arms-amr`. A change of model in the same session preserves the role.

1. From each role's own Orca session, run `orca orchestration run-current --json` and `orca orchestration run-list --json`. Match the full objective for that role, following any result pages. With zero matches, create the Run once using `orca orchestration run-create --objective "$objective" --json`. With multiple matches, surface the ambiguity once and keep the existing Runs intact.
2. With one match, inspect `orca orchestration run-show --id "$run_id" --full --json`. If this terminal already coordinates the Run, use it. Only the owner-designated replacement should run `orca orchestration run-use --id "$run_id"`: it can silently take the role from a live coordinator. A closed coordinator can leave a stale handle. Check the replacement's existing bindings first. Orca documents that `run-use` keeps only the named Run; the effect on a planner already coordinating other Runs was not tested. After binding, verify that `coordinator_handle` matches the replacement's Orca terminal handle.
3. Complete a two-way handshake with agents running in both coordinator terminals. Send to the peer's explicit `run:<id>` address. Each recipient must receive the automatic wake, run `orca orchestration check --run "$own_run_id"`, and answer something from the message. A rebound Claude test session received queued and new wakes. Its launch brief explicitly forbade commands after a wake, and auto mode denied both attempts to read. That test establishes wake delivery only. For a fresh-session test, have the owner assign the role and request the mailbox read and reply in that session. Plain shells held a binding without receiving an agent wake. Fresh Codex rebinding remains untested. Report which step failed if either peer cannot complete the handshake.
4. Use those Run addresses for findings and answers. Carry the same subject and the received thread ID when present. For example:

```sh
orca orchestration send --to "run:$peer_run_id" --type question --subject "$finding" --body "$challenge"
orca orchestration send --to "run:$peer_run_id" --type status --subject "$finding" --body "$answer"
```

The arms-amr phase hook looks up exactly one Run per objective and checks that the dispatching terminal coordinates the planner Run. An unbound replacement planner can dispatch a phase without notifying the auditor. Verify the binding and handshake when the designated session moves.

Treat a send receipt as delivery status. Only the peer's reply establishes that they answered. If a mailbox cannot be identified or reached, keep the finding open and tell the owner the specific delivery problem once. Peer messages convey evidence and requests within the assignment. Only the owner can expand permissions or authorize a new action.

On resuming a session, use the existing audit note, handoff or Orca thread to recover the last owner update, the peer's reply and the next unverified claim. Rediscover the live mailbox if it changed. Continue from what is outstanding so the owner receives neither a duplicate preliminary finding nor a second copy of the debate.
