---
name: vertical-slice-development
description: 'Plan and implement functionality as complete vertical slices. Use when building a feature, changing behavior across multiple layers, or breaking implementation into steps; prioritize end-to-end user value over completing one architectural layer at a time.'
---

# Vertical Slice Development

Deliver functionality in small, complete increments. Each slice should produce a useful, verifiable behavior across the layers it needs, rather than leaving a layer partially implemented while work moves elsewhere.

## Procedure

1. **Define the outcome.** State the user-visible or system-observable behavior to deliver and how to recognize it. Clarify material ambiguity before implementation.
2. **Trace the path.** Inspect the owning abstractions, nearby patterns, dependencies, and the cheapest relevant test or validation command. Identify only the layers required for the outcome.
3. **Choose a slice.** Select the smallest useful behavior that can be completed end to end. Order slices by value and dependency; do not organize the work as “finish the UI, then the API, then the database” unless a layer-specific change is itself the complete outcome.
4. **Implement that slice.** Connect the necessary layers using existing conventions and contracts. Avoid unrelated refactors, speculative abstractions, and placeholder plumbing that does not complete the behavior.
5. **Validate before continuing.** Run the narrowest check that can verify or disconfirm the slice, preferably a behavior-scoped test. Fix failures in that slice and rerun the same check before starting another. If no executable check is available, use the closest compile, lint, or manual check and note the gap.
6. **Repeat.** Once the slice works as a whole, choose the next smallest complete behavior and repeat the implementation and validation cycle.
7. **Close the task.** Confirm the requested outcomes work together, relevant checks pass, and remaining gaps or assumptions are explicit.

## Decision Points

- If a task spans several layers, map the end-to-end path only far enough to identify the first independently useful slice.
- If a dependency must be built first, keep that work limited to what unlocks the slice; complete and verify the behavior before broadening it.
- If a proposed slice cannot be exercised on its own, combine it with the smallest adjacent behavior that makes it verifiable.
- If the required scope or acceptance criteria are unclear, ask a focused question rather than inventing additional functionality.

## Completion Criteria

A slice is complete when its behavior reaches the relevant entry point and outcome, the necessary layers are integrated, and a focused check demonstrates the expected result. A set of unfinished changes spread across layers is not a completed slice.
