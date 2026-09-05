---
name: implement
description: Implement a scoped code change through exploration, relevant tests, bounded fixes, independent review, and final verification. Use for features, bug fixes, and behavior-changing refactors; do not use for review-only requests, open-ended research, repository bootstrap, or trivial typo/comment-only edits that need no development loop.
---

# Implement

This `SKILL.md` is the self-contained runtime source for the implementation workflow. It must remain usable after the Skill directory is installed outside this repository. `docs/development-workflow.md` is human-facing architecture documentation, not a runtime dependency. Keep the workflow proportional to task risk.

Treat an implementation request as authorization to carry its stated scope through verification and review, subject to applicable approval requirements. Adapt the plan as new evidence or user steering arrives without dropping unfinished requested work. These sections describe the required outcomes and boundaries, not a sequence of user approval checkpoints.

## 1. Understand

- Establish the requested outcome, scope, constraints, prohibited changes, and completion evidence from the request, prior conversation, and relevant files.
- Do not ask again for choices or valid authorization already provided. Ask only about missing information that materially changes the outcome or scope and cannot be resolved from existing evidence. Make reversible routine implementation choices using existing patterns and disclose material assumptions.
- Separate facts from assumptions and identify material uncertainty.
- Preserve unrelated user changes.
- Pause only steps that depend on missing information, authorization, or user action; continue independent work already within scope and authorization. State the affected step, the concrete blocker, and whether user judgment or action is needed. Do not perform an action requiring explicit approval before receiving that approval, bypass prohibitions, or risk user-owned data or settings to keep working.

## 2. Explore

- Trace the actual execution or data path before editing.
- Find relevant tests, configuration, conventions, and the closest existing pattern.
- Explore directly when the task is small and locations are clear.
- Use the read-only Explorer subagent when locations are unclear, multiple modules are involved, architecture or execution flow must be mapped, or exploration noise would pollute the main context.
- Delegate a concrete independent exploration task while continuing useful work locally. Use an available read-only role; a plugin does not install or enforce a subagent sandbox. If that role is unavailable, report the limitation and continue permitted direct exploration rather than stalling the whole task.
- Require a concise summary: relevant files, current flow, existing patterns, constraints, risks, and recommended files to modify.

## 3. Plan

- Choose the smallest coherent change that satisfies the outcome.
- Avoid unrelated refactoring, speculative features, dependencies, and abstractions.
- Select relevant build, tests, and project verification before implementation.

## 4. Implement

- Follow existing architecture and conventions.
- Keep the change focused and internally consistent.
- Add or update tests when behavior changes or regression risk warrants them.
- Do not weaken tests to make the change pass.

## 5. Test and bounded fix loop

- Run the narrowest relevant tests first and broader verification when justified.
- On failure, diagnose using evidence, make the smallest fix, and retest.
- Limit fix-and-retest iterations for the same failure to 3. The initial verification is not a fix iteration; one attempted fix and its relevant retest count as one iteration. At the limit, stop that loop, not independent authorized work. Do not reset the limit by changing workflow stages or relabeling the same failure, or repeat checks without a changed input or concrete evidence that a rerun is useful.
- If still failing, report the failing verification, attempted fixes, current cause hypothesis, remaining impact, and whether human judgment or action is needed. Do not claim the affected work is complete.

## 6. Independent review

- After code or behavior changes and relevant tests, use the read-only Reviewer subagent.
- Reviewer uses the bundled [review Skill](../review/SKILL.md) as the canonical checklist and reports Critical and High counts. Prefer an available Reviewer with a read-only sandbox. A prose instruction to avoid edits is not evidence of that sandbox; disclose unavailable enforcement and do not silently substitute a weaker boundary where read-only isolation is required.
- Reviewer may be skipped for behavior-neutral typo, comment-only, or very small documentation changes. State the reason when skipping.

## 7. Bounded review fix loop

- Fix Critical/High findings, rerun relevant tests, and request re-review.
- Limit the review loop to 2 review cycles, including the initial review. At the limit, stop that loop and continue only independent authorized work.
- Do not loop indefinitely on Medium/Low polish. Prioritize actual correctness and impact over the label alone.
- If Critical/High risk remains, report it instead of claiming completion.

## 8. Final verification and diff review

- Run the project verification entrypoint when available. A command may supply evidence for multiple build/test/check requirements. Reuse results for the same relevant source and environment state; rerun when subsequent changes, failures, or environment changes invalidate them.
- If final verification fails, return to diagnosis, an in-scope fix, and retesting within the remaining Test/Fix limit. Moving to final verification does not reset either loop's limit.
- If a fix after review changes code or behavior, rerun affected verification and obtain independent review of that change within the remaining review cycles. Earlier review counts do not establish the result for an unreviewed change. If a required check or review cannot be completed within the limits, report the affected work as incomplete.
- Review the complete diff for scope creep, accidental edits, debug output, and missed call sites.
- Claim DONE only when the requested outcome and applicable project completion conditions are met. Evidence must include passing supported build/compile, relevant tests, project verification, and either an actual Reviewer result of Critical = 0 and High = 0 or the permitted skip condition and its reason. A skipped, unavailable, or not-run review is not a zero-finding result. Reviewer unavailability does not itself permit skipping an otherwise required independent review. Explain unsupported checks without inventing requirements; unavailable required evidence or a failed required check is not a completed requirement.
- Distinguish passed, failed, skipped, unavailable, and not-run checks.

## 9. Report

- Lead with the implemented outcome.
- Summarize meaningful decisions and files changed.
- Report exact verification evidence, Reviewer counts or skip reason, and remaining risk or unverified areas.
