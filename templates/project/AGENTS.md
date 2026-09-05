# Project Guidance

## Source of Truth

- `<path to requirements or design document>`

## Commands

- Build: `<command>`
- Test: `<command>`
- Verification: `<command>`

## Architecture Constraints

- `<project-specific constraint>`

## Scope Constraints

- `<what this phase includes or excludes>`

## Prohibited Actions and Approval Requirements

- Never perform: `<project-specific action that must not occur>`
- Requires explicit approval: `<project-specific action, approval scope, timing, prerequisites, and whether earlier approval remains valid>`

Populate these separately from actual project requirements. Template placeholders do not create approval requirements; do not reclassify a prohibited action as approval-gated without an explicit policy change.

## Completion Conditions

- `<observable condition>`
- Build/compile: `<required command and expected result, or unavailable reason>`
- Relevant tests: `<required command and expected result, or unavailable reason>`
- Project verification: `<required command and expected result, or unavailable reason>`
- Reviewer: `Critical = 0, High = 0`, or `<documented low-risk skip reason>`

Map each command to the evidence it supplies. Reuse results for unchanged relevant source and environment state; rerun when subsequent changes, failures, or environment changes invalidate them. Do not record failed, unavailable, or not-run checks as passed, or a skipped review as zero findings.
