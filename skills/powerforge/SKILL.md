---
name: powerforge
description: Phase-aware composition of superpowers (methodology) + zforge (workflow) + distributed-architect (boundary analysis). Use when starting any development task that spans design, implementation, review, or debugging — especially multi-phase features. Also use when you're a subagent and need to know which methodology skills apply to your current phase. Trigger whenever you see superpowers and zforge both available and are about to do real development work.
---

# Powerforge — Skill Composition Router

Superpowers and zforge are complementary plugins with distinct roles. Without explicit guidance, Claude tends to either skip one or use them out of order. This skill defines which skills to invoke, in what order, for each development phase.

## Plugin Roles

- **superpowers** = methodology (HOW you work): TDD, verification, systematic debugging, brainstorming, code review
- **zforge** = workflow (WHAT you build): structured plans, phase templates, orchestration, async state design, progress tracking
- **distributed-architect** = boundary analysis (WHERE things break): distributed system correctness at component boundaries

## Phase Router

Determine which phase you're in from the user's intent, then follow the composition for that phase.

### 1. Design — "build X", "plan X", "let's create X"

1. `superpowers:brainstorming` — explore intent, refine requirements, propose approaches
2. `zforge:/plan` — structured planning with scope assessment, async state design, persistent docs

Brainstorming produces the design spec. /plan turns it into phased architecture with checklists. Do not skip brainstorming and jump straight to /plan — unexamined assumptions compound across phases.

### 2. Execution — "execute the plan", "start building", `/feature-orchestrate`

`zforge:/feature-orchestrate` or `zforge:/feature-resume` spawns phase agents.

Each phase agent should apply:
- `superpowers:test-driven-development` — RED-GREEN-REFACTOR within the phase
- `superpowers:verification-before-completion` — evidence (test output, curl response, etc.) before claiming DONE

Between phases, the orchestrator applies:
- `superpowers:requesting-code-review` — spec compliance check per completed phase

### 3. Review — after implementation is complete

Run these in sequence:
1. `zforge:/review` — 4 parallel reviewers with confidence scoring (80+ threshold)
2. `superpowers:requesting-code-review` — quality review of specific concerns
3. `distributed-architect:dist-check` — boundary correctness analysis if the change crosses component boundaries (check the project's topology file)

### 4. Debugging — "something's broken", "this test fails", investigating failures

1. `superpowers:systematic-debugging` — 4-phase root cause analysis (always start here)
2. `zforge:async-reasoning` — add this if the bug involves async state, race conditions, or concurrent timelines

### 5. Completion — "we're done", "let's merge", "create the PR"

`superpowers:finishing-a-development-branch` — structured decision on merge/PR/cleanup.

## For Subagents

If you're a phase agent spawned by an orchestrator:
- You're in **phase 2 (Execution)**
- Apply TDD and verification to your phase's checklist
- You don't need to invoke brainstorming, /plan, or /review — the orchestrator handles phase transitions

## When NOT to Use This

- Single-file edits, quick fixes, or questions that don't need methodology
- Tasks where the user explicitly says to skip process ("just do it", "no TDD")
- User instructions (CLAUDE.md) always override skill guidance
