---
description: "RPI Plan: scope, task-centered handoff, change map selection and readiness."
---

# RPI Plan Reference

Use [decisions](plan-decisions-and-critique.md) and the [implementation plan](../templates/implementation-plan.md). Write a single implementation-ready plan at `.copilot-tracking/plans/YYYY-MM-DD/work-slug-plan.md` without `applyTo`. Keep the template's heading order, machine markers and block names. **Never change source or start Implementation from standalone Plan.**

## Flow

1. Establish task, scope, decision owner and write boundary. Inspect relevant local code, tests, configuration and supplied evidence first. Check [business sources](plan-decisions-and-critique.md#business-source-citations). Use Research only for a material unknown that local inspection can't settle. Don't preload it or Critique.
2. Record user direction, goals, requirements, dependencies, risks, decisions and first phase direction. Persist before the [planning opening](plan-decisions-and-critique.md#planning-opening-and-material-updates). Resolve [material choices](plan-decisions-and-critique.md#planning-decision-walkthrough); don't guess or weaken requirements.
3. Organize phases by outcomes and tasks by dependency. Each task carries the context its implementer needs; cite shared facts by ID rather than repeating them. Use [phase and task blocks](plan-decisions-and-critique.md#phase-and-task-blocks). Leave local verification mechanics to Implement. Initialize `## Follow-Up Items` with `* None`.
4. Stabilize the [change map](#change-map), then apply [independent critique](plan-decisions-and-critique.md#independent-critique). Reconcile findings, dependencies, summary, readiness, next action and the template self-check before handoff.

## Inputs

* Start from the request and supplied decisions, issue, draft, notes or research. Preserve user decisions. For another session's canonical plan, keep content and IDs, check readiness and open decisions, apply normal gates and revise only if asked. Never equate supply with consent.
* Standalone/manual decisions are `user-owned`; automatic uses `agent-owned` unless `user-retained`. Accept `critique=auto|standard|deep|skip`, `critique-effort` and subagent preferences per SKILL.md.

## Artifact paths

Use [SKILL.md](../SKILL.md) for all paths and IDs. A new request in one session gets a new work slug and plan; continue `Pxx`, `Pxx-Txx`, `D#`, `FR-` and `NFR-` numbering. Plan owns its plan, invoking Research or Critique only when active. The matching changes record is created by Implement, not Plan.

## Artifact audience and order

The template is the section checklist. Keep facts in one place. Remove empty optional sections (Goals through Sources when inapplicable), examples, placeholders and unused decision or finding rows. Keep `Planning Readiness and Next Step` authoritative. Never put per-task status or acceptance blocks in the plan.

## Formatting conventions

Use backticks for code, commands, symbols and not-yet-created paths. Once files exist, link with workspace-relative text and file-relative targets (from a dated plan, `../../../` for repo files, `../../` for sibling tracking areas). No line numbers or `#file:`. Apply the same rules in Changes.

## Identity and markers

Use one stable task ID. Preserve `<!-- rpi:phase id=Pxx -->` and `<!-- rpi:task id=Pxx-Txx -->` immediately above their checkbox headings. Plan leaves new work unchecked. Navigate by marker, ID and heading.

## Executive summary

After Task Metadata state the outcome, why, planning status, readiness and uncertainty in plain language. Include `### What You May Not Know` for non-obvious constraints. Synchronize after every material change, decision or critique; stale summaries block readiness.

## Implementation-time updates and follow-up items

* For accepted Review/Refine findings, append new `Pxx` to this plan. Keep checked work and numbering. Cite `RV-xxx`/`RF-xxx` in task `Requirements:` and `References:`. No automatic repeat critique for a plan update; honor the full-session repeat rule when applicable.
* Reconcile affected tasks, markers, dependencies, map tags/phase lines and summary. Change confirmed direction only if intent changes. Remove superseded instructions. Significant or divergent scope, safety, architecture, dependency or requirement changes need a user decision before dependent work resumes.
* Implement may add `Guidance:` immediately after a later task's `Details:` to point to a newly created API, path or fixture. Out-of-scope work belongs only in `## Follow-Up Items` with rationale and owner, outside completion claims.

## Change map

**One or two parts and no connection changes:** use one sentence under `## Phase Checklist` naming them. Skip the diagram reference. Otherwise read [plan-change-map.md](plan-change-map.md) now: show `### After` for the final result and `### Before` only for connection changes or removals. Each phase always gets its `Changes in the map:` line, even without a diagram. Re-evaluate the branch when scope changes.

## Phase Constraints, Stop Rules & Handoff

* Block on an unresolved critical evidence gap. Mark `Revise` for open blocking findings or no progress. Never infer a human signature requirement from self-checks or a missing critique.
* Standalone or `new-session` target: stop; if ready, suggest `/rpi phase=implement plan=<path>` with the expected changes path. Otherwise name the clearing action. In a full session return readiness, decisions, trade-offs, critique and research status, paths and blockers to orchestration for the approval gate. Use SKILL.md for closeout.
