<!-- markdownlint-disable-file -->
# RPI Plan: {{task_name}}

## Task Metadata

* Task ID: {{task_id}}
* Task slug: {{task_slug}}
* Plan date: {{YYYY-MM-DD}}

## Executive Summary

* Bottom line: {{outcome}}
* Why this matters: {{impact}}
* Planning result: {{execution_and_readiness_with_reason}}
* Confidence and uncertainty: {{basis_and_limit}}

### What You May Not Know

* {{non_obvious_constraint_and_effect}}

## Phase Checklist

<!-- Insert the sentence or change map selected in references/plan.md. For diagrams only: ### Before when needed, then ### After, key and walk-through. -->

<!-- rpi:phase id=P01 -->
### [ ] P01: {{phase_name}}

Goals:
* {{capability_and_reason}}

Dependencies:
* {{phases_or_none}}

Changes in the map: {{affected_parts}}

<!-- rpi:task id=P01-T01 -->
#### [ ] P01-T01: {{task_name}}

Goals:
* {{observable_outcome}}

Requirements:
* {{requirement_ids_and_binding_conditions}}

Details:
* {{evidence_context_approach_and_limits}}

References:
* [{{workspace/relative/path}}]({{path_relative_to_plan}}): {{why}}

Dependencies:
* {{tasks_or_none}}

## User Decisions and Requirements

### Confirmed User Direction

* {{current_intent}}

### Planning Decisions and Feedback

| Group | Decision or feedback item | Status | Owner | Rationale or input needed | Evidence | Planning impact |
|---|---|---|---|---|---|---|
| D1 | {{item}} | {{confirmed/proposed/deferred/unresolved/input requested}} | {{owner}} | {{why_or_question}} | {{source}} | {{affected_work}} |

<!-- Only for a choice awaiting user input: -->
#### D1: {{short_title}}

{{one_line_question}}

* A: {{option_and_effect}}
* B: {{option_and_effect}}

## Planning Readiness and Next Step

| Field | Record |
|---|---|
| Planning execution and readiness | {{Complete/Partial/Blocked/Needs clarification}} / {{Ready/Not ready/Blocked}}: {{reason}} |
| Decision participation | {{owner_mode_provenance}} |
| Blockers | {{current_or_none}} |
| Latest critique | {{link_and_verdict_or_skip_reason}} |
| Relevant research | {{link_or_reason_not_applicable}} |
| Plan | {{plan_link}} |
| Changes-record role | {{changes_path}} is implementation evidence |
| Continuation owner | {{owner}} |
| Required gates or confirmations | {{passed_pending_or_failed}} |
| Next action | {{next_step_or_clearing_action}} |

## Goals

* {{goal}}

## Scope and Non-Goals

### In Scope

* {{outcome}}

### Non-Goals

* {{exclusion}}

## Functional Requirements

* FR-001: {{observable_requirement}}

## Non-Functional Requirements

* NFR-001: {{quality_threshold_and_condition}}

## Risks and Open Questions

| Priority | Type | Risk, question, or planning item | Affected work | Impact | Smallest action or evidence needed | Owner |
|---|---|---|---|---|---|---|
| {{H/M/L}} | {{type}} | {{item}} | {{task_or_plan}} | {{impact}} | {{next}} | {{owner}} |

## Dependencies

* {{prerequisite_and_reason}}

## Sources

* [{{workspace/relative/path}}]({{path_relative_to_plan}}): {{relevance}}
* {{business_source_search_and_result}}

## Critique Disposition

* Critique setting and provenance: {{setting_and_source}}
* Critique status: {{not_run_started_skipped_Complete_Partial_Blocked_or_not_produced}}
* Latest critique and verdict: {{path_and_Pass_Revise_Blocked_or_unavailable_or_not_applicable}}
* Earlier critiques: {{paths_or_none}}
* Limitations: {{interruption_kind_and_next_action_or_none}}

| Critique run and finding | Disposition | Action owner | Exact resolving evidence | Decision route | Plan response or residual risk |
|---|---|---|---|---|---|
| {{PC_xxx}} | {{open/resolved/superseded/accepted with risk}} | {{owner}} | {{evidence}} | {{route}} | {{response}} |

## Artifact Self-Check

* [ ] Summary and readiness match the direction, decisions, scope, task order, gates, owner and next step.
* [ ] Every requirement is cited. Markers, task blocks, dependencies, sources, paths and links are correct.
* [ ] Change map or sentence follows the selected branch. Phase lines agree; any preview limitation is recorded.
* [ ] Decisions, risks, blockers and findings have owners, evidence and next actions. Critique disposition is complete; no readiness claim rests on an interrupted assessment.
* [ ] Follow-ups are outside active completion claims.
* Checked sections: {{checked}}
* Missing or limited sections: {{limits_or_none}}

## Follow-Up Items

* None

## Handoff

* Authoritative implementation handoff: Planning Readiness and Next Step
