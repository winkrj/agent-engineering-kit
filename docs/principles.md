# Principles

## Outcome over novelty

새 기술의 개수보다 개발 시간, 사람 개입, 결과 품질의 실제 변화를 본다. Subagent, Hook, Loop, Graph가 존재하거나 유행한다는 사실만으로 도입하지 않는다.

관련 코드 탐색 실패, 반복 실수, 테스트 실패 후 조기 종료, 자기 리뷰 한계, Context 오염, 반복 지시나 사람 검증 같은 문제가 실제 개발에서 반복될 때만 해결 후보로 검토한다.

## Productivity over automation

Agent Engineering 자체를 연구하는 것이 목적이 아니다. 구성이 실제 프로젝트 개발 시간을 줄이고 결과물의 품질을 높이는지를 본다.

Agent 구조가 복잡해졌지만 사용자가 더 많이 관리해야 한다면 실패다. Token 사용량이 늘어도 사람의 수정 시간이 크게 줄고 품질이 높아지면 성공일 수 있다. 자동화율이나 AI가 생성한 코드 양보다 다음을 평가한다.

- 사람의 개입 횟수와 직접 수정한 코드
- AI가 만든 회귀와 재작업 횟수
- 작업 완료까지 걸린 전체 흐름
- 테스트와 리뷰에서 발견된 문제
- 최종 결과의 품질

## Good defaults before local optimization

구현 후 검증, 독립 review, 실패 원인 분석과 재테스트처럼 널리 검증되고 Codex가 공식 지원하는 품질 패턴은 개인이 존재 가치부터 다시 실험하지 않고 Stable 기본값으로 채택할 수 있다.

직접 검증할 것은 개인 환경에서 언제 적용할지, token과 시간 비용, retry 한도, 자동화 수준이다.

## Evidence before personal promotion

한 프로젝트의 취향이나 일회성 사건을 개인 Global rule 또는 고급 Stable 자동화로 바로 승격하지 않는다.

- 한 번 발생한 문제는 기록하거나 무시한다.
- 비슷한 문제가 반복되면 pattern 후보로 분류한다.
- 여러 Task 또는 Project에서 반복되면 개인 환경의 Stable 개선 후보로 본다.
- Deterministic하게 막을 수 있으면 prompt보다 script 또는 tool을 우선한다.

## Minimum coherent change

요구사항을 만족하는 가장 작은 일관된 변경을 우선한다. 기존 architecture와 convention을 존중하고, 필요가 입증되지 않은 dependency와 abstraction을 피한다.

## Deterministic verification

AI 판단이 필요 없는 compile, test, lint, format, dependency check는 재현 가능한 command와 기존 tool로 해결한다. 실행한 검사, 실패한 검사, 실행하지 못한 검사를 명확히 구분한다.

## Layered context

책임에 따라 지침을 분리한다.

- Global AGENTS에는 거의 모든 작업에 적용되고 짧게 표현할 가치가 있는 원칙만 둔다.
- Project AGENTS와 문서에는 특정 repository의 기술, architecture, phase 제약을 둔다.
- Skill은 입력과 기대 출력이 비교적 명확한 반복 workflow 한 가지에 집중한다.
- v0.1 custom agent는 독립 Reviewer와 복잡한 탐색을 위한 조건부 Explorer로 제한한다.
- Hook은 반드시 거쳐야 하는 deterministic lifecycle 동작이 Skill instruction만으로 부족할 때 검토한다.
- Loop에는 Goal, Verification, Failure feedback, Retry limit, Stop condition이 있어야 한다. v0.1은 Test/Fix 3회, Review/Fix 2회 한도를 사용한다.
- Orchestration은 하나의 선형 workflow로 해결하기 어려운 작업에만 사용한다.

## Minimum necessary level

Agent Engineering Level이 높을수록 좋은 것이 아니다. v0.1이 Level 1~5의 기본 capability를 제공하더라도 Task를 해결하는 최소 Level만 사용한다.

## Safe ownership boundaries

설치와 업데이트는 사용자 소유 파일을 덮어쓰거나 삭제하지 않는다. 충돌은 명시적으로 보고하고 사람이 해결할 수 있게 한다.

## Stable change questions

새 Stable 기능을 추가하기 전에 다음을 설명할 수 있어야 한다.

- 어떤 반복 문제를 해결하는가?
- 기존 방법으로 왜 충분하지 않았는가?
- 사용자가 관리해야 할 복잡도는 얼마나 늘어나는가?
- 어떤 실제 프로젝트에서 검증했는가?
- 실패하면 어떻게 비활성화할 수 있는가?

## Documentation follows behavior

문서와 동작이 다르면 실제 동작을 검증하고 문서를 수정한다. 지원하지 않는 기능을 구현된 것처럼 설명하지 않는다.
