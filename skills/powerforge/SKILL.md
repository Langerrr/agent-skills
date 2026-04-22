---
name: powerforge
description: This skill should be used when the user asks to "build X", "plan this feature", "execute the plan", "this test fails", "something's broken", "investigate this bug", "we're done", or starts any multi-phase feature work or debugging of a concrete problem. It routes feature development and debugging across superpowers (methodology), zforge (planning and orchestration), compound-engineering (debug rigor and knowledge capture), and distributed-architect (boundary analysis), picking the right plugin for each phase. This skill should also be used when a subagent needs to know which methodology skills apply to its current phase. If the user's request is open-ended exploration instead ("what should we improve", "this system feels wrong", "give me ideas for optimizing X"), this skill should pause and recommend compound-engineering directly — its ce:ideate → ce:brainstorm → ce:plan → ce:work spine is purpose-built for grounded improvement hunting.
---

# Powerforge — Feature Development Router

Four plugins cover feature development end-to-end, each strongest in a different phase. Without explicit guidance, the model tends to skip one or apply them out of order — or worse, layer conflicting planning skills on the same feature. This skill routes each phase to the plugin that dominates it.

**Scope:** Targeted work — feature development (requirements known) and debugging (a concrete failure: broken test, reproducible bug, failing deploy). Features enter at Phase 1; bugs enter at Phase 4. Out of scope: open-ended exploration with no defined problem yet ("what should we improve", "this feels wrong but I don't know why"). For that mode, pause and suggest `compound-engineering` directly.

## Plugin Roles

Each plugin is used only where it dominates. Layering multiple planning skills on one feature produces incompatible artifacts and wastes effort.

- **superpowers** = brainstorming (dialogue-driven requirements exploration) and methodology discipline (TDD, verification-before-completion). Its `writing-plans` skill tends to produce 2k+ line plans that are unreadable and unmodifiable, so plan ownership goes to zforge; its subagent execution flow generates constant permission prompts on long tasks, so execution ownership also goes to zforge.
- **zforge** = planning and execution (WHAT you build and HOW it runs): phase files stay under ~500 lines, `/feature-orchestrate` runs long tasks without permission fatigue, persistent phase templates and signal monitoring.
- **compound-engineering** = debugging rigor and knowledge capture within the feature pipeline. `ce:debug` adds a hypothesis+prediction gate before any code change. `ce:compound` / `ce:compound-refresh` captures solved problems to `docs/solutions/` as reusable knowledge, so the next occurrence is a 2-minute search instead of a 30-minute re-investigation. CE's full problem-centric spine exists but is invoked outside this router.
- **distributed-architect** = boundary analysis (WHERE things break): distributed system correctness at component boundaries

## Phase Router

Match the user's intent to a phase, then follow the composition for that phase.

### 1. Design — "build X", "plan X", "let's create X"

1. `superpowers:brainstorming` — explore intent, refine requirements, propose approaches
2. `zforge:/plan` — hand brainstorming output off; /plan writes the persistent multi-file docs via zforge templates

**Hard plan-file rule (context-resilient):**
Any artifact that captures requirements, architecture, or implementation plan MUST use zforge's multi-file template structure, not a single long file — no matter the preceding context length. This rule is not overridden by how much exploration has already happened.

Concretely:
- Brainstorming is a **dialogue**, not a file-writing step. Do not write a standalone long spec document.
- For any plan or spec artifact, invoke `zforge:/plan` so it owns the multi-file layout under the project's feature docs directory (commonly `docs/{feature}/`, but some projects use alternatives like `internal-docs/{feature}/` — let `/plan` resolve the path per project convention).
- If brainstorming produced written content worth keeping, pass it to `/plan` via `--spec`.
- Before writing any planning file yourself, load `zforge:template-conventions` to confirm file ownership and target layout.

Do not skip brainstorming and jump straight to /plan — unexamined assumptions compound across phases.

### 2. Execution — "execute the plan", "start building", `/feature-orchestrate`

`zforge:/feature-orchestrate` or `zforge:/feature-resume` spawns phase agents.

Phase agents apply:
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

1. `superpowers:systematic-debugging` — 4-phase root cause analysis (always start here for investigation discipline)
2. `compound-engineering:ce-debug` — reproduce, trace causal chain, form testable hypothesis with prediction, then test-first fix. Apply the hypothesis+prediction gate before any code change
3. `zforge:async-reasoning` — add this if the bug involves async state, race conditions, or concurrent timelines inside a single component
4. `distributed-architect:dist-debug` — add this if the failure crosses component boundaries (cross-service, cross-process, distributed races). Backward root-cause tracing from symptom to the cause boundary

### 5. Completion — "we're done", "let's merge", "create the PR"

`superpowers:finishing-a-development-branch` — structured decision on merge/PR/cleanup.

### 6. Compound — after a bug is fixed or a non-trivial decision lands

1. `compound-engineering:ce-compound` — dispatches parallel research subagents to classify the problem, extract the solution structure, detect overlap with existing `docs/solutions/` entries, and write a new learning (or fold into an existing one when overlap is high)
2. `compound-engineering:ce-compound-refresh <scope>` — only when `ce-compound`'s overlap detector flagged related older docs that may now be stale or contradicted

Run this phase for: solved bugs worth remembering, architectural decisions, non-obvious workarounds, and pattern discoveries. Skip for: trivial typo fixes, mechanical refactors, or anything already covered by an existing doc with no new insight.

## For Subagents

A phase agent spawned by an orchestrator is in **Phase 2 (Execution)**. Apply TDD and verification-before-completion to the phase checklist. Skip brainstorming, /plan, and /review — the orchestrator handles phase transitions.

## When NOT to Use This

- Single-file edits, quick fixes, or questions that don't need methodology
- Tasks where the user explicitly says to skip process ("just do it", "no TDD")
- User instructions (CLAUDE.md) always override skill guidance
