---
name: bootstrap-project
description: Bootstrap a new application repository from confirmed requirements, including project guidance, context, a real verification entrypoint, and initial build/test evidence. Use when starting a new project; do not impose a framework or architecture before requirements select it, and do not use for ordinary changes to an established repository.
---

# Bootstrap Project

## 1. Confirm requirements

- Establish the project purpose, users, initial deliverable, constraints, and completion conditions.
- Separate v0 requirements from future possibilities.
- Resolve only decisions that materially affect the bootstrap.

## 2. Confirm the technology stack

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
- Stop before the first product Task. Bootstrap completion and product implementation are separate work.
- Do not continue into product implementation unless explicitly requested after bootstrap review.
