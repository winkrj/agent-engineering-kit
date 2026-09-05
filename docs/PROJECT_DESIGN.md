# Agent Engineering Kit — 프로젝트 설계 기준서 v0.1

## 0. 프로젝트 정의

`agent-engineering-kit`은 AI coding agent를 실제 소프트웨어 개발에 빠르고 높은 품질로 사용하기 위한 개인 표준 개발 환경을 Git으로 관리하는 프로젝트다.

특정 애플리케이션이나 framework를 구현하지 않는다. 여러 실제 프로젝트에서 재사용하며, 첫 적용 프로젝트가 Spring Boot/Kotlin 기반이더라도 Kit 자체는 기술 중립적으로 유지한다.

다음 요소의 책임과 적용 범위를 관리한다.

- Context Engineering
- AGENTS.md
- Agent Skills
- deterministic verification
- Subagents
- bounded fix/review loops
- Hooks
- Multi-Agent orchestration
- MCP
- Evals
- 향후 등장하는 Agent Engineering 기법

최종 목적은 다음과 같다.

> AI Agent 기술을 많이 사용하는 것이 아니라, 이미 유효한 개발 패턴은 좋은 기본값으로 제공하고 실제 프로젝트 경험을 통해 적용 범위와 자동화 수준을 지속적으로 개선하는 개인 AI 개발 환경을 만든다.

---

# 1. 가장 중요한 원칙

## 1.1 기술 수집이 목적이 아니다

새 기술의 존재나 유행만으로 도입하지 않는다. 높은 Agent Engineering Level 자체가 목표가 아니다. 실제 개발 속도와 품질이 목표다.

Planner, 다수의 specialist agent, Graph, 장시간 자율 실행처럼 운영 비용이 큰 구성은 해결할 문제가 명확할 때만 검토한다.

## 1.2 널리 검증된 품질 패턴은 합리적인 기본값으로 채택한다

모든 Agent Engineering 기법의 존재 가치를 개인이 처음부터 다시 입증할 필요는 없다. 널리 검증되었고 현재 Codex가 공식 지원하는 다음 개발 품질 패턴은 v0.1 Stable baseline으로 채택한다.

- 구현 후 실제 테스트와 검증
- 구현 context와 분리된 코드 리뷰
- 테스트 실패 원인 분석, 수정, 재테스트
- Critical/High review finding 수정 후 재검증과 재리뷰
- 복잡하거나 불확실한 코드 탐색의 별도 context 분리

직접 검증할 대상은 패턴 자체보다 개인 개발 환경에서의 적용 범위, 비용, retry 한도, 자동화 수준이다.

## 1.3 개발 생산성이 우선이다

가장 중요한 질문은 다음이다.

> 이 구성이 실제 프로젝트 개발 시간을 줄이고 결과물의 품질을 높이는가?

Agent 구조가 복잡해졌지만 사용자가 더 많이 관리해야 한다면 실패다. Token 사용량이 증가해도 사람의 수정 시간과 반복 지시가 크게 줄고 품질이 높아지면 성공일 수 있다.

## 1.4 생성 코드 양을 생산성으로 보지 않는다

다음을 평가한다.

- 사람의 개입 횟수
- 사람이 직접 수정한 코드
- AI가 만든 회귀
- 재작업 횟수
- 완료까지 걸린 전체 흐름
- build/test/review에서 발견된 문제
- 최종 결과의 품질

---

# 2. 프로젝트 역할과 Feedback Loop

이 repository는 실제 애플리케이션 repository가 아니다. 표준 AI 개발 환경을 실제 프로젝트에 제공하고, 그 경험을 다시 Kit에 반영한다.

```text
agent-engineering-kit
        │ install / update
        ▼
개인 Codex 환경
        │
        ├── Project A
        ├── Project B
        └── Future Projects
```

```text
Real Project
    ↓
AI 사용과 verification
    ↓
성공 / 실패 / 사람 개입
    ↓
원인과 적용 범위 분류
    ↓
Kit 개선
    ↓
다음 프로젝트에서 재사용
```

---

# 3. Source of Truth와 책임 분리

## Global AGENTS

거의 모든 프로젝트와 작업에 적용되는 짧은 개인 개발 원칙을 둔다. Framework 사용법, 긴 workflow, 특정 프로젝트 제약은 넣지 않는다.

## Project AGENTS와 Project Docs

특정 repository의 Source of Truth, build/test 명령, architecture, technology, phase, scope, 금지 사항을 둔다.

## Skills

반복되는 작업을 어떤 순서로 수행할지 정의한다. `implement` Skill은 단계 보류, retry 한도와 DONE evidence의 실행 기준이며, `review` Skill은 review 방법, checklist, finding format의 canonical source다. 설계 문서는 실행 규칙을 중복 정의하지 않고 해당 Skill을 참조한다.

## Deterministic Tools

AI 판단이 필요 없는 compile, test, lint, format, dependency check, verification은 script 또는 기존 도구로 수행한다.

## Subagents

독립된 context가 품질이나 main context 보존에 도움이 되는 좁은 작업에 사용한다. v0.1은 Reviewer와 조건부 Explorer만 Stable로 제공한다.

## Loops

사용자의 반복 continuation prompt를 줄이기 위한 workflow 규칙이다. 별도 orchestration framework가 아니라 Codex 기본 실행과 Skills로 수행하며 반드시 bounded해야 한다.

---

# 4. v0.1 Stable Baseline

v0.1 Stable은 다음을 포함한다.

1. Global AGENTS
2. Reusable Skills
3. Reviewer subagent
4. Conditional Explorer subagent
5. bounded Test → Diagnose → Fix → Retest loop
6. bounded Review → Fix → Retest → Re-review loop
7. deterministic project verification
8. install / update / doctor

Stable은 모든 Task에서 모든 기능을 무조건 실행한다는 뜻이 아니다. Reviewer는 일반적인 코드 변경에서 기본값이며, Explorer는 복잡하거나 불확실한 탐색에만 사용한다.

---

# 5. Stable Development Workflow

```text
REQUEST
   ↓
UNDERSTAND
   ↓
EXPLORE
   ├─ simple task → main agent
   └─ complex/uncertain task → explorer subagent
   ↓
PLAN
   ↓
IMPLEMENT
   ↓
TEST
   │
   ├─ PASS
   │
   └─ FAIL
          ↓
       DIAGNOSE
          ↓
         FIX
          ↓
       RETEST
       max 3 fix iterations per failure
   ↓
REVIEW
   ↓
Reviewer subagent
   │
   ├─ no Critical/High findings
   │
   └─ Critical/High findings
          ↓
         FIX
          ↓
         TEST
          ↓
       RE-REVIEW
       max 2 review cycles including initial review
   ↓
FINAL VERIFICATION
   ↓
DONE
```

목적은 자동화율을 높이는 것이 아니라 다음 반복 지시를 줄이는 것이다.

- 테스트해
- 실패했으니 다시 고쳐
- 다시 테스트해
- 코드 리뷰해
- 이 finding을 고쳐
- 다시 확인해

작고 명확한 문서, comment, typo 변경은 불필요한 subagent와 review cycle을 생략할 수 있다.

---

# 6. Explorer Routing

작은 Task는 Main Agent가 직접 탐색한다. 다음 조건 중 하나 이상이 의미 있게 해당하면 Explorer를 사용한다.

- 관련 코드 위치가 불명확하다.
- 여러 module 또는 package에 영향을 준다.
- 실제 execution path나 data flow를 먼저 이해해야 한다.
- 기존 architecture 또는 convention 조사가 필요하다.
- 큰 repository의 탐색 결과가 main context를 오염시킬 가능성이 크다.

Explorer는 read-only로 동작하고 구현하지 않는다. Raw dump 대신 다음 구조의 짧은 summary를 반환한다.

v0.1 custom agent의 `name = "explorer"`는 Codex built-in explorer보다 Kit의 routing과 output contract를 우선하기 위해 의도적으로 같은 이름을 사용한다.

- relevant files
- current flow
- existing patterns
- constraints
- risks
- recommended files to modify

---

# 7. Reviewer

Reviewer는 구현자와 별도 context에서 실제 review를 수행하는 read-only agent다. 코드 수정 주체가 아니다.

Review 우선순위는 다음과 같다.

1. correctness
2. behavior regression
3. data loss / data consistency
4. security
5. concurrency / transaction boundary
6. missing or weak tests
7. performance risk
8. maintainability

취향성 formatting, 근거 없는 architecture 재설계, Task 범위 밖의 대규모 refactoring, finding 수를 채우기 위한 지적을 피한다.

Finding에는 가능한 경우 severity, file/location, problem, evidence, impact, suggested direction을 포함한다. 문제가 없으면 clean이라고 명시한다.

`skills/review/SKILL.md`가 review workflow와 quality rule의 canonical source다. Reviewer agent config는 역할, read-only 경계, Skill 사용 지시만 간결하게 유지해 drift를 줄인다.

---

# 8. Bounded Loops와 단계 보류

## 8.1 Test/Fix Loop

동일한 실패에 대한 수정–재검증의 횟수, 한도 도달 시 보고 항목과 독립 작업의 지속 기준은 [`implement` §5](../skills/implement/SKILL.md#5-test-and-bounded-fix-loop)를 따른다. 실패 한도는 작업 전체를 즉시 반환하라는 뜻이 아니다.

## 8.2 Review/Fix Loop

최초 review를 포함한 횟수 제한과 해결되지 않은 Critical/High의 처리 기준은 [`implement` §7](../skills/implement/SKILL.md#7-bounded-review-fix-loop)를 따른다.

## 8.3 명확화와 승인에 의존하는 단계

승인되지 않은 외부 변경 또는 사용자 조치 때문에 진행할 수 없는 단계의 보류와 독립적인 승인 범위 준비·검증의 지속은 [`implement` §1](../skills/implement/SKILL.md#1-understand)을 따른다. 외부 상태 변경 자체를 새 승인 요구로 해석하지 않는다. 명시적인 승인 요건, 금지 사항과 사용자 소유 데이터·설정의 보호는 유지한다.

---

# 9. DONE의 정의

AI의 완료 주장만으로 DONE이 되지 않는다. 검증 evidence, 결과 재사용, 허용된 Reviewer 생략과 미검증 영역의 표시는 [`implement` §8](../skills/implement/SKILL.md#8-final-verification-and-diff-review)을 따른다. 프로젝트 고유의 완료 조건은 Project AGENTS에 기록한다.

---

# 10. Stable과 Experimental

## Stable

널리 검증된 일반 개발 품질 패턴이면서 현재 Codex가 공식 지원하고, v0.1의 범위와 운영 비용이 명확한 구성이다.

## Experimental

현재 기본 개발 흐름에 필요한지 불명확하거나 운영 비용이 큰 구성이다.

- planner subagent
- specialist DB / architecture / security agents
- parallel implementers
- parallel write workflows
- graph orchestration
- Agents SDK orchestration
- MCP-based advanced workflows
- long-running autonomous workflows
- automatic task classifier / router
- automatic Harness self-evolution
- sophisticated eval optimizer

새 기술이라는 이유만으로 Experimental인 것이 아니다. Reviewer, 조건부 Explorer, 기본 bounded loops는 더 이상 Experimental이 아니다.

---

# 11. Feedback와 승격 규칙

한 번 발생한 실수를 무조건 Global rule로 승격하지 않는다.

```text
문제 발견
  ↓
Project-specific? → Project AGENTS / Project Docs
  ↓ NO
Framework/domain-specific? → 해당 Skill 또는 domain guidance
  ↓ NO
여러 프로젝트에 적용되는 일반 문제? → Global Skill / Global AGENTS 후보
  ↓ NO
deterministic하게 방지 가능한가? → Script / Tool 후보
  ↓
추가 변경 불필요
```

모든 Task를 기록하지 않는다. 의미 있는 실패, 개선, 반복 개입만 `docs/experiments/` 형식으로 기록한다.

널리 검증된 품질 패턴은 Stable 기본값으로 채택할 수 있다. 새로운 개인 규칙이나 고급 자동화는 실제 환경에서 비용과 적용 범위를 관찰한 뒤 승격한다.

---

# 12. Agent Engineering Level

```text
Level 0 — Vanilla
Level 1 — Context: Global / Project AGENTS
Level 2 — Reusable Workflow: Skills
Level 3 — Deterministic Verification: scripts / tools
Level 4 — Delegation: Reviewer / conditional Explorer
Level 5 — Bounded Loop: Test/Fix and Review/Fix
Level 6 — Orchestration: Graph / MCP / Agents SDK
```

v0.1은 Level 1~5의 최소 Stable baseline을 제공하지만 모든 Task가 Level 5를 사용해야 하는 것은 아니다. Task에 필요한 최소 Level을 사용한다.

---

# 13. v0.1 Repository 구조

```text
agent-engineering-kit/
├── README.md
├── AGENTS.md
├── CHANGELOG.md
├── .codex/
│   └── agents/
│       ├── reviewer.toml
│       └── explorer.toml
├── docs/
│   ├── PROJECT_DESIGN.md
│   ├── principles.md
│   ├── development-workflow.md
│   └── experiments/
│       └── README.md
├── global/
│   └── AGENTS.md
├── skills/
│   ├── implement/SKILL.md
│   ├── review/SKILL.md
│   └── bootstrap-project/SKILL.md
├── templates/
│   └── project/
│       ├── AGENTS.md
│       ├── PROJECT_CONTEXT.md
│       └── verify.sh
├── scripts/
│   ├── install.sh
│   ├── update.sh
│   └── doctor.sh
└── experimental/
    └── README.md
```

미래 기능을 보여주기 위한 빈 directory나 별도 orchestration framework는 만들지 않는다.

---

# 14. v0.1 Component 기준

## 14.1 Global AGENTS

기술 중립적인 최소 원칙만 포함한다. 실제 검증, 실패 공개, 사용자 변경 보존, 최소 변경, 기존 pattern 우선을 다룬다.

## 14.2 implement Skill

다음 workflow를 제공한다.

```text
Understand
→ Explore
→ Plan
→ Implement
→ Test
→ bounded Fix loop when needed
→ Reviewer
→ bounded Review fix loop when needed
→ Final Verification
→ Report
```

Explorer는 조건부다. 일반 코드 변경은 Reviewer가 기본이며, 사소한 문서/comment/typo 변경은 명시적 이유와 함께 생략할 수 있다.

## 14.3 review Skill과 Reviewer agent

- `review` Skill: review 방법, checklist, finding format, quality rules
- `reviewer` agent: 별도 context에서 Skill 원칙으로 실제 review를 수행

## 14.4 Project verification

Template `verify.sh`는 프로젝트별 실제 build/test/check 명령을 위한 entrypoint다. 명령이 없을 때 성공을 출력하지 않는다.

## 14.5 install / update / doctor

Stable Global AGENTS, Skills, Reviewer, Explorer를 관리한다. 기존 사용자 파일을 덮어쓰거나 삭제하지 않는다. 충돌과 partial state를 명확히 보고한다.

---

# 15. Codex 공식 기능 기준

현재 공식 OpenAI documentation을 우선한다.

- Global AGENTS: `${CODEX_HOME:-$HOME/.codex}/AGENTS.md`
- User Skills: `$HOME/.agents/skills/<skill>/SKILL.md`
- Project custom agents: `.codex/agents/*.toml`
- User custom agents: `${CODEX_HOME:-$HOME/.codex}/agents/*.toml`
- Custom agent 필수 fields: `name`, `description`, `developer_instructions`

Skill directory symlink는 공식 지원된다. Custom agent file symlink는 공식 문서가 명시적으로 보장하지 않으므로 실제 discovery 검증 결과를 우선하고, 불확실하면 안전한 설치 전략과 제한을 문서화한다.

Hooks는 v0.1 bounded workflow에 필요하지 않으므로 구현하지 않는다.

---

# 16. 변경의 품질 기준

새 기능을 추가할 때 다음을 설명할 수 있어야 한다.

- 어떤 개발 품질 또는 반복 개입 문제를 해결하는가?
- 널리 검증된 기본 패턴인가, 개인 환경 검증이 필요한 자동화인가?
- 사용자가 관리할 복잡도는 얼마나 늘어나는가?
- 적용 범위와 종료 조건은 무엇인가?
- 실패하면 어떻게 중단하거나 비활성화하는가?

---

# 17. 프로젝트 성공 조건

- 새 프로젝트가 표준 AI 개발 환경에서 시작된다.
- AI가 구현 후 검증 없이 종료하는 일이 줄어든다.
- 테스트 실패 시 사용자가 다시 “고쳐”라고 말하는 횟수가 줄어든다.
- 독립 Reviewer가 실제 위험을 검토한다.
- 복잡한 탐색은 별도 context로 격리할 수 있다.
- AI의 완료 주장보다 evidence가 DONE을 결정한다.
- Project-specific 지식과 Global AI 개발 방법이 분리된다.
- 실제 프로젝트 경험이 다음 프로젝트 환경 개선으로 축적된다.
- Git history로 표준 개발 환경의 변화를 추적할 수 있다.

최종 목표는 다음 문장이다.

> AI Agent 기술을 많이 사용하는 것이 아니라, 이미 유효한 개발 패턴은 좋은 기본값으로 제공하고 실제 프로젝트 경험을 통해 적용 범위와 자동화 수준을 지속적으로 개선하는 개인 AI 개발 환경을 만든다.
