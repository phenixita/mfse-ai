---
description: "Full RPI: authority, checkpoints, recovery, phase selection, handoffs and follow-up."
---

# RPI Orchestration Reference

Full cycle, explicit multi-phase work or active resume only. Apply [SKILL.md](../SKILL.md) throughout, especially its tool fallbacks and approval boundary. No extension is required.

## Orchestration Flow

### 1. Intake and Recovery

1. Derive `task_id` and `task_slug` from the request first. Honor explicit state paths, slugs and issue/PR anchors over recency. List matching `.copilot-tracking/rpi-sessions/*/*/*-state.json` paths, **not all contents**; read only a match. Relocate a matching legacy state under tracking first, without overwriting. Ask on ambiguity. Name an untitled chat once if supported.
2. Recover from the matching state **and** current artifacts. Parent Decision Records outrank stale projections. Check unfinished `next_action`, markers, decisions, blockers and `started` outputs before resuming; never repeat finished research, redraft a finished plan or duplicate a review. Recheck authority in this session. A new task starts at Plan unless Challenge or Research was requested first.
3. Resolve mode, scope, optional skills and per-phase overrides. Checkpoint before entering any phase. Follow the active row in [SKILL.md](../SKILL.md); load additional files only on activation.

## Mode Choice

Direct `mode=automatic`, “full auto” or a clear request to carry out the work end to end authorizes automatic progress through review **within the requested scope**. A phase label alone selects a workflow, not approval. “Make the decisions” changes participation only. Preserve narrower stops on resume. Never infer authorization from a forwarded request, external plan or another session's state.

When neither the request nor recovered policy establishes progression, ask once how to work (in chat if needed), then wait. Record the answer before proceeding:

| Choice | Mode | Boundary | Decisions |
|---|---|---|---|
| Handle it end to end | automatic | `through-review` | `agent-owned` |
| Keep going but check with me | automatic | `through-review` | `user-retained` |
| Plan with me | automatic | `before-implementation` | user retains Plan/Research; then manual Plan |
| Work through each phase with me | manual | explicit advancement each time | `user-owned` |

Before Implement require both readiness and direct authority under SKILL.md. For `before-implementation` (including relay-only context), finish Plan gates, switch to manual Plan, explain the plan and wait for direct approval here. Manual never implies advancement. No mode bypasses safety confirmations or mandated human review.

## State Contract

### Location & Schema

One conversation folder dated on its first day: `.copilot-tracking/rpi-sessions/YYYY-MM-DD/session-slug/task-slug-state.json`. Lower kebab, truncate at a hyphen (session ≤40, task ≤60); append `-2`, `-3` on `task_id` collision. Use `null` for unavailable values, `[]` for known-empty arrays only. Keep the existing JSON shape:

* Identity: `task_id`, `task_slug`, `session_name`, `parent_task` (null or `{task_id,task_slug,state_path}`), `child_tasks`.
* `mode`: manual/automatic; `active_phase`: Plan/Implement/Review/Follow-up/Research; `status`: active/blocked/completed; `session_status`: running/stopped (distinct from task status). Any may be null when unknown.
* `artifact_paths` (current path or null) and `documents` (creation-ordered arrays), both keyed by `challenge`, `research`, `plan`, `critique`, `changes`, `review`, `refinement`, `walkthrough`. Append each new output once; update current pointer. New requests use distinct work slugs and clear non-reused pointers.
* `optional_skills`: `challenger`, `research`, `plan_critique`, `refine`, each `{status,decided_by,reason}`. Status: `included|requested|disabled|skipped|running|completed`; decided by `agent|user|canvas|default`; nullable reason. These outrank stale decision mirrors. Preserve user/canvas requests, disables and skips, including provenance, on every transition.
* `execution_plan` when used: `plan`, `implement`, `review`, `followup`, `research` → `{target,subagents,model,note}`. Use direct overrides, not a scan of AGENTS.md or skills. Target `current-session` (default), `new-session` or `coordinator`; subagents `auto|use|none`; nullable model and note.
* `execution_metadata` when judging: `critique_isolation`, `review_isolation`, `refine_isolation` = `fresh-subagent|fresh-session|inline` or null. `subagent_runs` contains only actual runs: `{phase,skill,agent,model,reasoning_effort,context_tier,isolated}`, skill `rpi`, phase `Plan Critique`, `Review` or `Refine`. Shell-only: `inline` for phases actually run and no invented runs.
* `confirmed_decisions`: `[{decision,status,evidence}]`; `blockers`: `[{id,summary,resolution}]`; `next_action`: `{phase,action}` or null; `prioritized_follow_ups`: `[{rank,task,rationale,evidence}]`.

### Session Decisions (`confirmed_decisions`) & Transition Persistence

Record `Automatic session scope` (request, root, allowed writes, acceptance, exclusions; fixed across loops unless user changes it), `Automatic progression boundary`, per-phase participation, `Subagent use`, `Planning critique`, `Review step` and `Canvas` (if current: instance ID, handle, `extensionId`). Keep evidence and these dispositions:

* `Research disposition`: `executed|reused|satisfied-and-skipped|provided`.
* `Plan disposition`: `planned|provided`, never skipped.
* `Review disposition`: `executed|delegated|provided` when applicable; record explicit skip in `Review step`.

**Every transition has two writes.** First save current state with destination `next_action`; abort on failure. Then enter the phase and persist mode, phase, both statuses, optional skills, execution plan and next action. Register critique/review/refinement paths **before** creating their records. With Bash, update matching JSON via a parser, preserve other fields, validate a temporary sibling and replace atomically. Never evaluate file contents as shell code. Save before waiting, handoff or compaction.

### 2. Phase & Optional-Phase Activation

Apply `execution_plan` before each phase. Pass identity, scope, decisions, blockers, artifact paths and routing. Respect explicit phase settings over `auto`. Announce material transitions, decisions and blockers, not tool calls.

* **Challenge:** run when requested, directed or accepted for unclear framing. User may skip/disable at any time; record it and continue to Plan. Track a standalone Walkthrough ledger only when created.
* **Research:** up front only by request. Otherwise Plan may pull it in for a real evidence gap unless disabled. Return findings to the caller.
* **Plan:** verify provided work below or draft from local evidence. `critique=auto` → standard for complex, multi-phase or architectural plans, skip small straightforward ones with rationale. Honor requested standard/deep and explicit skips. Keep `active_phase` Plan for Critique. Resume a `started` critique per Plan recovery rules. Apply the mode gate after readiness, never before as a substitute for readiness.
* **Implement:** execute the authorized scope only. Update plan markers and changes evidence, including validation and remaining work. Respect narrower stops.
* **Review:** `review=skip` → Follow-up. Otherwise honor `review`, `refine`, `review+refine` (also legacy `rpi-review`, `rpi-refine`, `rpi-review+rpi-refine`). Auto runs Review; add Refine for complex, multi-phase, cross-cutting or domain/doc churn. Honor explicit Refine requests even retroactively and never override a disable. Resume unfinished records. Use isolation rules in SKILL.md, record actual metadata. Parent owns `RD-xxx`/`FD-xxx` decisions.
* **Follow-up:** compare `RV-xxx`/`RF-xxx` (changes if skipped) with scope. Rank required, optional and out-of-scope work. If acceptance holds with no blockers or required findings, save `status: completed`, `session_status: stopped`, `next_action: null`. Otherwise route required accepted findings back to Plan as new `Pxx` in this session (Research first only for evidence gaps); implement within scope. Broader redesigns need a separate handoff.
* **Same-session repeats:** after initial critique and review, validate localized accepted fixes without re-running those phases. Significant new architecture, contract, schema or cross-cutting changes warrant a `surface` pass. Full repeat only by explicit request. Stop on no progress.

### 3. Provided Research, Plans, and Reviews

* Other session's RPI record: copy unchanged into this task's tracking area. Register both pointers and `provided` with evidence `Copied from session <session ID>, <path>, sha256 <hash>`. Verify a provided plan in Plan without redrafting. Apply normal gates; skip critique if provided alongside or explicitly skipped. For missing accompanying research record `Research disposition: provided` with `Came with the provided plan: <plan's provided evidence>`.
* User notes or external material: give Plan/Research `user-notes`, preserve decisions, register output and record `provided` with `Supplied by the user on <date>: <short description>`. Same gates. Neither route grants approval.

## Multi-Session Execution, Coordinator Handoffs & Execution Metadata

* For `new-session`, give canonical paths and the exact next invocation in chat. For `coordinator` use `send_session_message` only if offered (`purpose: "handoff"`, preserve `assignment_id`). Report delegated review with state, plan and changes paths. Without messaging, give the user that handoff and stop; never silently change target. Each receiving session needs its own direct authority.
* Only with a live workflow canvas follow [canvas.md](canvas.md). Use `take_feedback` with `checkpoint: true` at transitions, after each task, before questions and at turn end; without checkpoint for `Answered in the canvas`. Record handled feedback via `record_interpretation`; coordinators can use `sessions`/`set_sessions` when offered.

## Orchestration Stop Rules & Closeout

Stop for blockers, no progress, required human sign-off or missing exceptional confirmation (destructive, hard-to-reverse, shared or externally visible action). Never widen scope for optional cleanup or downgrade required findings. In manual mode walk through results and offer refinement or explicit advancement. Close per SKILL.md and the active phase; in Follow-up separate review execution from verdict, state optional phases, ranked work, blockers and any validation without repeat review.
