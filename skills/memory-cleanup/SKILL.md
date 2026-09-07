---
name: memory-cleanup
description: Audit, consolidate and scope Claude's own memory files — `~/.claude/memory/` and `~/.claude/projects/*/memory/`. Use this whenever the user says memory is making Claude behave oddly, inconsistently or "weirdly", asks what memories exist or to read them back, wants to prune, merge, rescope or delete them, or mentions conflicting rules, unclear boundaries, or memories written without their approval. Also use before writing any new memory file, to check whether an existing one already covers it and where the fact actually belongs. Not for CLAUDE.md files — those belong to claude-md-management.
allowed-tools: Read, Write, Edit, Glob, Grep, Bash
---

# Memory Cleanup

Every memory file was true when it was written. That is exactly why the tree goes bad: nothing
in a file says where its rule stops, so each one widens until it meets another, and which one
wins depends on which got weighted that day. The user experiences this as inconsistency — the
same situation handled two different ways in two sessions, with no way to see why.

So this is not a quality review of individual files. A file-by-file pass will find nothing
wrong, because nothing *is* wrong file-by-file. The defect lives between files, and only a
whole-tree sweep exposes it.

## Rules of engagement

Memory is the user's, not yours. Two things hold throughout:

- **Never delete, move or rewrite a memory file without an explicit yes on that specific file.**
- **Show the full proposed body of anything you intend to write.** Not a summary, not "I'll note
  that". Approval covers what was shown; if the wording changes on the way to disk, show it again.

Work in stages and report after each. A user who asked "what's in there?" has not asked you to
start deleting.

## The pass

### 1. Read the whole set in one sweep

```bash
ls -la ~/.claude/memory/ ~/.claude/projects/*/memory/ 2>/dev/null
```

Then read every file in the directories in scope, in one or two batched calls. Do not evaluate
as you go — conflicts are invisible until the set sits side by side. If the user named one
project, still list the others so they know the size of what remains.

### 2. Sort by kind before judging quality

Three piles:

| Pile | What it is | Where it belongs |
|---|---|---|
| **Domain content** | How some system works, prompt-writing rules, code conventions | Repo docs, or an archive folder |
| **Duplicated fact** | Something the repo already records in code, config or CI | Nowhere — delete |
| **Behavioural rule** | How to work with *this person* | Memory. This is the only real pile |

Most bloat is piles one and two wearing the costume of the third.

### 3. Verify the duplicated pile instead of relocating it

Before moving anything, grep the repo for the fact. Two things happen constantly:

- The fact is already recorded, so there is nothing to move — just delete.
- The memory's copy has **decayed** and is now wrong, while the repo's version is right.

Nothing ever checks a memory file, so a copied constant, hostname or unit name rots silently.
Finding one wrong is normal, not surprising. Say so plainly when you find it.

### 4. Group the behavioural rules by what they govern

Group by subject, never by date. Four files each governing "how much should I write" look
unrelated when read one at a time and obviously redundant when stacked. Name each group by the
decision it controls: how much to say, when to ask, how to diagnose, what to propose.

### 5. Collapse each group to the question behind it

Where the files in a group disagree, the disagreement **is** the missing boundary — and it is
almost always one question that separates them. Write that question down as the top line of the
merged file, then show how each surface resolves through it.

### 6. Turn answers into questions

This is the part that decides whether the cleanup lasts. Enumerated cases, thresholds, file
paths and tool names decay the moment something is renamed. A question does not:

- Decays: *"an evidence row in `02_plan.md` or `05_XX_*.md` is binding"*
- Holds: *"was this line written in order to be checked later?"*

The rule of thumb: name the thought and leave the answer to the model reading it. A model
decides well at the point of decision and skips the decision entirely when the file already
supplied one.

### 7. Delete whatever the question already answers

After writing the question, most of the old bullets are derivable from it — cut them. Keep only
what the question cannot reach:

- **Facts about the person** (how they phrase corrections, what they prefer under pressure).
- **Counter-intuitive traps**, where the system actively pushes the wrong way and the general
  rule would mislead.

If a bullet is neither, it is padding that will later read as a contradiction.

### 8. Test each surviving rule against a workflow the user actually runs

A rule that is true in general can be false inside a specific system. *"Spec prose is intent,
not a contract"* is sound advice about design docs and dangerously wrong inside a workflow where
a declared row is a verification contract. For each surviving rule, ask: which tool, plugin or
process does this collide with? Then write the boundary into the file.

Generic truth is where scope bugs hide.

### 9. Cut retractions and history

A memory that opens by explaining what an earlier memory got wrong is arguing with a reader who
was never in the conversation. Delete the forensics; keep the rule. The same goes for a dated
incident that only justifies a line nobody disputes.

Keep the *why* only where it is the evidence for the rule and a reader would otherwise get it
wrong.

### 10. Treat "I don't recognize this one" as a verdict

If the user does not recognize a rule that has been shaping behaviour, that is the strongest
delete signal in the set — stronger than your own read of its quality. When it happens, show
them what the file actually claims before acting, so the decision is theirs and informed.

## Where things go when they leave

- **A teammate or another machine would need it** → repo docs (`CLAUDE.md`, `docs/`, a design
  spec). Ask the user which, rather than choosing.
- **Domain content with no current home** → an archive folder in the relevant repo, with a short
  README naming where it came from and that nothing reads it any more.
- **The repo already records it** → delete outright.
- **Only this person, only this machine** → it stays.

After any move, fix the index: `MEMORY.md` is one line per memory and holds no content of its
own. Then grep the remaining files for `[[wiki-links]]` and repair anything now dangling.

```bash
grep -ho '\[\[[a-z_-]*\]\]' <memory-dir>/*.md | sort -u
```

## Four tests when writing a new memory

Run these before proposing a file, not after:

1. Would a teammate or another machine need this? → repo docs, not memory.
2. Does the repo already record it? → nothing; a copy only rots.
3. Is it about how this person works, unexpressible in code? → memory.
4. One incident, or a repeated pattern? → **one incident is a mistake, not a rule.**

And never write a memory because the user was angry. Frustration marks a moment, not a rule.
What gets written then is always wider than what they meant, because the emotion sets the scope
instead of the correction. If it is a real pattern it will still be a pattern once the work is
fixed — propose it then.

## Reporting

Read the set back before proposing anything: what each file says in one line, then the collisions
you found, stated as which rules meet and what boundary is missing between them. Let the user
choose the order of attack. They will often delete things you would have kept, and that is the
point — a rule they do not recognize is not serving them.
