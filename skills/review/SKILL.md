---
name: review
description: Review an existing code change for concrete defects and regression risk, prioritizing correctness and impact. Use for diffs, pull requests, or review-only requests; do not implement the change unless explicitly asked, and do not invent findings when evidence is absent.
---

# Review

This Skill is the canonical review workflow for both direct review requests and the read-only Reviewer subagent. Keep the Reviewer agent configuration concise and update review policy here.

## Scope and context

- Read the request, repository guidance, changed code, and relevant surrounding code.
- Trace affected execution paths and compare with existing behavior and tests.
- Review the change as written; do not turn the task into a redesign.

## Risk order

Prioritize findings in this order:

1. correctness
2. behavior regression
3. data loss or consistency
4. security
5. concurrency or transaction behavior
6. missing tests
7. performance
8. maintainability

Formatting and preference-based comments do not outrank actual risk.

## Validate findings

- Require concrete evidence from code, behavior, tests, or reproducible reasoning.
- Check whether nearby guards, callers, configuration, or invariants already address the concern.
- Describe realistic impact; avoid hypothetical claims without a reachable path.
- Do not create a finding merely to fill the report.

## Report

Order findings by severity. Include when possible:

- severity
- precise location
- problem
- evidence or trigger
- impact
- suggested direction, without over-prescribing an implementation

Report total Critical and High counts. After findings, briefly state residual testing gaps or assumptions. If there are no findings, explicitly report the review as clean and mention only material unverified areas.
