---
name: bootstrap-project
description: Bootstrap a new application repository from confirmed requirements, including project guidance, context, a real verification entrypoint, and initial build/test evidence. Use when starting a new project; do not impose a framework or architecture before requirements select it, and do not use for ordinary changes to an established repository.
---

# Bootstrap Project

## 1. Establish requirements

- Establish the project purpose, users, initial deliverable, constraints, and completion conditions from the request, prior conversation, and relevant files.
- Separate v0 requirements from future possibilities.
- Resolve only decisions that materially affect the bootstrap.
- Do not ask again for choices or valid authorization already provided. Ask only about missing information that materially changes the outcome or scope and cannot be resolved from existing evidence. Make reversible routine choices using established patterns and disclose material assumptions.
- Continue independent authorized work while a question is pending. These clarification rules do not replace explicit approval requirements or the post-bootstrap request required below.

## 2. Select the technology stack from requirements

- Derive language, framework, build tool, runtime, and persistence needs from requirements.
- Prefer the smallest supported stack.
- Do not add infrastructure, dependencies, or architecture for unrequested future features.

## 3. Bootstrap the repository

- Inspect the target directory and preserve existing work.
- Generate only the selected stack's necessary files.
- Initialize version control when requested and review generated defaults.

## 4. Add project guidance

- Create a concise project `AGENTS.md` with Source of Truth, real commands, architecture and scope constraints, prohibited actions, and completion conditions.
- Do not duplicate global guidance.

## 5. Record project context

- Create `PROJECT_CONTEXT.md` covering purpose, current architecture, technology decisions, constraints, current phase, and open questions.
- Record decisions that future agents would otherwise need to rediscover.

## 6. Create verification entrypoint

- Provide one simple project-specific verification command or script.
- Configure it with actual build, test, lint, or check commands supported by the project.
- Never report success from an empty placeholder.

## 7. Run real verification

- Run the initial build and relevant tests or checks.
- Fix bootstrap defects within scope.
- Report exact successful, failed, and not-run checks.

## 8. End bootstrap

- Review repository status and the complete generated structure.
- Summarize decisions, verification evidence, known limitations, and the next product task.
- Stop before the first product Task. Bootstrap completion and completion of the entire user request are separate states.
- Present the bootstrap result for the user's review. Start product implementation only after the user has reviewed that result and explicitly requested the product work; a follow-up instruction to proceed is the approval signal. An earlier combined request does not replace this post-bootstrap request.
- Report bootstrap as complete only when its completion conditions are met; otherwise report remaining bootstrap blockers and checks without claiming bootstrap completion.
- If product implementation was requested, report it as awaiting the post-review request. Do not report the entire request as complete while requested product work remains.
