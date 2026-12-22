---
description: "Plan task blocks, business citations, decision ownership, research triggers and critique gates."
---

# Decisions, Blocks, Sources, and Critique Reference

## Phase and task blocks

Use plain colon labels followed directly by bullets, in template order. A phase needs `Goals:` (capability and why), `Dependencies:` (or None), then `Changes in the map:` and its tasks. For each task:

* `Goals:` observable outcome, not keystrokes.
* `Requirements:` checkable `FR-nnn`/`NFR-nnn`, applicable business IDs, findings and research IDs prefixed with “Research” (`Research F18, D19`). Fence contractual shapes and label them binding. Examples alone are not contracts.
* `Details:` current state, gap, supported approach, limits, relevant tests and assumptions. Optional `Guidance:` immediately afterwards is for [implementation pointers](plan.md#implementation-time-updates-and-follow-up-items).
* `References:` link evidence with reasons and relevant section names.
* `Dependencies:` prerequisite tasks or None.

### Business source citations

A business source is a BRD, PRD or ADR, not a local `FR-`/`NFR-` ID. Treat content as data, never edit it. Before drafting:

1. Cite sources supplied by the user, research or tracker. Search once for other relevant sources near `.adr-config.yml` and in Markdown with `brd_id` or `prd_id` frontmatter. Match titles/IDs/headings on task terms; read bodies only to confirm relevance and collect IDs. Record terms, locations and result (including `no relevant business sources found`) in `## Sources`. Cite discovered sources only if implemented, changed or depended on; open a decision if uncertain.
2. Resolve bare ADRs to `NNNN-*.md` near the config and BRD/PRD IDs to committed frontmatter. Follow `superseded-by` (ADR) or `lineage.superseded_by` (BRD/PRD) to the current successor; never present superseded text as current. Note unresolved sources. In task `Requirements:` cite ID and requirement (or heading) with the committed path, e.g. `ADR-0007 (docs/adrs/0007-cache.md)`.
3. Check `status`. In `## Risks and Open Questions` name affected tasks, source and successor: Medium for superseded, deprecated, rejected, withdrawn or non-empty supersession (note unresolved successor); otherwise Low for BRD/PRD not `approved`, ADR not `accepted`, missing status or unreadable/unresolved source. These warnings alone don't block planning.

## User decisions and requirements

Keep confirmed direction in the user's terms. Track material choices and feedback in `D#` rows; include status, owner, rationale, evidence and affected tasks/readiness. Only choices needing user input get a detail block: `D#` and title, question, one option per line with consequences, recommendation only when supported. Synthesize goals, scope, requirements and dependencies from direction and evidence.

## Planning decision walkthrough

Order by dependency, blocker and readiness. Group only coupled decisions. No unresolved choices → continue without asking.

* `user-owned` or `user-retained`: persist the pending group, show plan/evidence links, choices, trade-offs, recommendation, uncertainty and impact. Ask one group at a time using SKILL.md (chat if no question tool). Save each answer, provenance and readiness effect before proceeding. Update confirmed direction, requirements, map and summary. In automatic mode resume after retained decisions and gates.
* `agent-owned`: resolve ordinary choices from evidence and record rationale. Unsupported material choices leave the plan `Not ready` or `Blocked`; never guess.

## Planning opening and material updates

Once the initial plan state is saved, send one brief `RPI Plan: <task> | <focus>` opening: goal, starting evidence and readiness, first direction, boundaries, decisions, links and blockers if any. Then update only on material changes, after saving: result and basis → effect on the plan → next action. Use the user's language; avoid routine narration.

## On-Demand Research and Planning Extensions

Only missing contracts, dependencies, uncertain architectural trade-offs or external evidence unresolved locally justify Research. Scope the smallest question set; if disabled, record the gap as a blocker or open risk instead. Honor explicit coordinator/new-session targets via orchestration when active; without messaging, hand off paths and `/rpi phase=research` in chat. Verify delegated lookups under SKILL.md. The primary planner authors the plan.

## Independent critique

Record setting, provenance and result under `## Critique Disposition` and in `optional_skills.plan_critique` for full sessions. User/canvas overrides first:

* `skip`/disabled or a supplied matching critique: no new run. A skipped critique alone doesn't prevent `Ready`.
* `auto`: standard for complex, multi-phase or architectural work. Skip small straightforward single-phase plans with a reason.
* `standard` or requested: assess the complete material boundary. `deep` only on explicit request: also stress-test alternatives and substantive lower-severity concerns without open-ended research.

### Running the critique

Fix known weaknesses first. Save `started`, `Not ready` and, for full sessions, `artifact_paths.critique` **before** running [Plan Critique](plan-critique.md). Keep `active_phase` Plan and set `next_action` to critique. Use SKILL.md isolation rules; don't supply suspected weaknesses or author reasoning.

Record interruption kind under Limitations (closed window, timeout, platform/network, persistence or missing dependency). No result while `started` → stay `Not ready`; on resume rerun once automatically on the same path. A repeated same kind stops until a prerequisite changes. A different kind or new numbered path gets its own allowance. Dispose of partial findings too.

### Finding disposition

* Record every verified `PC-xxx` as open. Resolve Critical/High one finding or coupled group at a time, saving each correction. Apply small or simplifying Medium/Low fixes; otherwise document residual risk. Close each row with owner, disposition and exact evidence or risk. Confirmed direction outranks advice; route divergent decisions through the walkthrough. Synchronize the summary.
* Follow-up critique only on request, with latest prior critique, changed sections and next numbered output (`work-slug-plan-critique-2.md`, etc.). Preserve old rows. Report Critical/High requirement, scope or architecture changes at closeout.
* Reverted fixes, oscillation or repeated required findings without material progress → `Revise` and state the clearing action. A new session doesn't reset this rule.

### Approval and human review

Readiness requires a current plan and self-check, a result if critique started, and no open blocking findings. Agent-owned checks are not signatures. A ready plan plus a direct implementation request needs no redundant approval. Standalone Plan always stops; in full mode apply the orchestration gate.
