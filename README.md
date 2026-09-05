# Agent Engineering Kit

Agent Engineering Kit은 Codex를 포함한 AI coding agent를 실제 개발에서 더 빠르고 안정적으로 사용하기 위한 개인 개발 환경이다. 특정 애플리케이션이나 프레임워크를 구현하지 않는다. 실제 프로젝트에서 효과가 반복 확인된 guidance, workflow, template, verification 방식을 Git으로 관리하고 재사용한다.

목표는 AI coding agent를 실제 소프트웨어 개발에 빠르고 높은 품질로 사용하는 개인 표준 개발 환경을 제공하는 것이다. 프로젝트를 할수록 적용 범위와 자동화 수준을 개선하여 다음 프로젝트가 더 나은 환경에서 시작하게 한다.

생산성을 AI가 생성한 코드 양이나 자동화율로 판단하지 않는다. 사람의 개입과 직접 수정, 회귀와 재작업, 전체 완료 시간, 검증에서 발견된 문제, 최종 품질을 본다.

## Stable과 Experimental

- **Stable**: 널리 검증된 개발 품질 패턴이면서 현재 Codex가 공식 지원하고, v0.1의 범위와 비용이 명확한 기본 환경이다.
- **Experimental**: 기본 개발 흐름에 필요한지 불명확하거나 운영 비용이 큰 고급 자동화다.

현재 설계의 Source of Truth는 [`docs/PROJECT_DESIGN.md`](docs/PROJECT_DESIGN.md)다.

높은 Agent Engineering Level 자체를 목표로 삼지 않는다. Task에 필요한 최소 Level만 사용한다.

```text
Level 0  Vanilla
Level 1  Context
Level 2  Reusable Workflow
Level 3  Deterministic Verification
Level 4  Delegation
Level 5  Bounded Development Loop
Level 6  Orchestration
```

## 책임 분리

- **Global AGENTS**: 거의 모든 프로젝트에 적용할 짧은 개인 개발 원칙
- **Project AGENTS와 Project Docs**: 특정 repository의 기술, architecture, phase, 명령과 금지 사항
- **Skills**: 반복되는 작업의 입력, 순서, 기대 결과
- **Deterministic Tools**: AI 판단이 필요 없는 build, test, lint, format, verification
- **Subagents**: 독립 review와 복잡한 탐색을 위한 read-only Reviewer와 조건부 Explorer
- **Bounded loops**: 실패 수정·재테스트와 review 수정·재리뷰의 종료 조건
- **Experimental**: Planner, parallel writes, Graph, 장기 자율 실행 등 운영 비용이 큰 후보

긴 workflow나 framework 사용법을 Global AGENTS에 넣지 않는다. 여러 Agent가 같은 파일을 동시에 수정하는 구조도 명확한 이점이 확인되기 전까지 만들지 않는다.

## v0.1이 지원하는 것

- 최소 전역 guidance인 `global/AGENTS.md`
- 구현, 리뷰, 새 프로젝트 bootstrap을 위한 instruction-only Skills
- 독립된 read-only Reviewer와 조건부 Explorer custom agents
- 동일한 실패에 최대 3회 Test/Fix와 최초 review 포함 최대 2회 Review/Fix workflow
- 프로젝트별 `AGENTS.md`, `PROJECT_CONTEXT.md`, `verify.sh` 시작 template
- 충돌을 감지하고 기존 사용자 파일을 보존하는 설치와 업데이트
- 설치 상태와 필수 파일을 확인하는 doctor
- 실제 프로젝트의 의미 있는 경험을 기록하는 가벼운 형식

Workflow의 실행 기준은 [`skills/implement/SKILL.md`](skills/implement/SKILL.md)이며, [`docs/development-workflow.md`](docs/development-workflow.md)는 적용 범위와 관련 지침을 설명한다.

## 설치

macOS에서 repository root에서 실행한다.

```sh
./scripts/install.sh
```

설치기는 다음 위치를 사용한다.

- Global guidance: `${CODEX_HOME:-$HOME/.codex}/AGENTS.md`
- User Skills: `${AEK_SKILLS_HOME:-$HOME/.agents/skills}`
- User custom agents: `${AEK_AGENTS_HOME:-${CODEX_HOME:-$HOME/.codex}/agents}`

Kit repository가 Source of Truth로 남도록 파일을 복사하지 않고 symlink한다. 기존 파일이나 다른 link와 충돌하면 아무것도 덮어쓰지 않고 중단한다.

Skill directory symlink는 공식 OpenAI 문서가 지원한다. Custom agent file symlink는 현재 문서에 명시적 보장이 없으므로 `doctor.sh`가 link와 TOML 구조를 검사하며, v0.1 개발 시점의 Codex config load로 호환성을 확인한다.

Custom `explorer`는 같은 이름의 Codex built-in agent보다 Kit의 조건부 routing과 구조화된 summary contract를 우선하기 위해 의도적으로 override한다.

repository를 옮긴 뒤 또는 변경 사항을 반영할 때는 다음을 실행한다.

```sh
./scripts/update.sh
```

상태 확인:

```sh
./scripts/doctor.sh
```

새 Codex 실행부터 갱신된 guidance, Skills, custom agents가 반영된다.

### 설치 후 custom agent smoke test

Custom agent file symlink는 공식 문서가 명시적으로 보장하지 않으므로 설치 후 새 Codex 실행에서 다음을 실제로 확인한다.

- Reviewer를 명시적으로 spawn하고 custom `reviewer`가 선택되는지 확인한다.
- Explorer를 명시적으로 spawn하고 custom `explorer`가 선택되는지 확인한다.
- Reviewer에게 파일 수정을 요청했을 때 read-only 경계를 유지하는지 확인한다.
- Explorer에게 파일 수정을 요청했을 때 read-only 경계를 유지하고 구조화된 exploration summary만 반환하는지 확인한다.

`./scripts/doctor.sh`는 link와 TOML 구조를 검사하지만 실제 spawn과 sandbox behavior를 대신 검증하지는 않는다.

## 다른 프로젝트에서 사용하기

1. `bootstrap-project` Skill을 사용해 프로젝트 요구사항과 기술 선택을 확인한다.
2. `templates/project/`를 출발점으로 프로젝트에 맞는 instruction과 context를 작성한다.
3. 실제 build/test/check 명령을 `verify.sh`에 넣고 실행한다.
4. 구현에는 `implement` Skill을 사용하고, 일반 코드 변경은 Reviewer가 독립 검토한다.
5. 복잡하거나 불확실한 탐색에만 Explorer를 사용한다.

Template는 그대로 복사해 끝내는 boilerplate가 아니다. 아직 요구되지 않은 framework, architecture, dependency를 넣지 않는다.

## Feedback을 Kit에 반영하기

모든 task를 기록하지 않는다. 의미 있는 실패, 반복적인 사람 개입, 개선 또는 새 pattern이 관찰되면 `docs/experiments/` 형식으로 기록한다. Project-specific, framework-specific, global, deterministic verification, agent, loop 후보로 분류한 뒤 변경 필요 여부를 결정한다.

한 번 발생한 개인 환경 문제는 기록하거나 무시한다. 비슷한 문제가 반복되면 pattern 후보로 분류하고, 여러 Task 또는 Project에서 반복되면 개인 규칙이나 고급 자동화의 Stable 개선 후보로 본다. Deterministic하게 막을 수 있는 문제는 prompt보다 script 또는 tool을 우선 검토한다.

## 아직 지원하지 않는 것

v0.1은 Planner와 specialist agents, parallel implementers, Hook 상태 머신, graph orchestration, Agents SDK orchestration, MCP 기반 고급 workflow, 장시간 자율 실행, 자동 router, Harness 자기 개선, 복잡한 eval optimizer를 구현하지 않는다. 후보와 기준은 [`experimental/README.md`](experimental/README.md)에 기록한다.

## Stable 변경 기준

개인 환경에 특화된 새 Stable 자동화는 다음 질문에 답할 수 있어야 한다.

- 어떤 반복 문제를 해결하는가?
- 기존 방법으로 왜 충분하지 않았는가?
- 사용자가 관리할 복잡도는 얼마나 늘어나는가?
- 어떤 실제 프로젝트에서 검증했는가?
- 실패하면 어떻게 비활성화할 수 있는가?

널리 검증되고 공식 지원되는 일반 개발 품질 패턴은 합리적인 기본값으로 채택할 수 있다. 개인화된 자동화가 위 질문에 답할 수 없다면 Stable에 추가하지 않는다.

## 성공 조건

새 프로젝트마다 AI 환경과 prompt를 다시 만들지 않아야 한다. 구현 후 검증 없는 종료와 사용자의 반복적인 “고쳐/다시 테스트해/리뷰해” 지시가 줄어들고, 독립 Reviewer와 조건부 Explorer를 사용할 수 있어야 한다. DONE은 주장보다 evidence로 결정하며, Project-specific 정보와 Global 방법을 분리한다.

## 개발

이 repository를 변경할 때는 root [`AGENTS.md`](AGENTS.md)와 설계 기준서를 따른다. 변경 후 최소한 다음을 실행한다.

```sh
sh -n scripts/install.sh scripts/update.sh scripts/doctor.sh templates/project/verify.sh
./scripts/doctor.sh
git diff --check
```
