# Stable Development Workflow

이 문서는 일반적인 코드 변경에 적용하는 v0.1 Stable workflow를 정의한다. [`PROJECT_DESIGN.md`](PROJECT_DESIGN.md)가 상위 Source of Truth이며, `implement` Skill이 이 workflow의 실행 지침이다.

## 기본 흐름

```text
Request
→ Understand
→ Explore
→ Plan
→ Implement
→ Test
→ Review
→ Final Verification
→ Done
```

## Explorer routing

작고 명확한 Task는 Main Agent가 직접 탐색한다. 다음 중 하나 이상이 의미 있게 해당하면 read-only Explorer를 사용한다.

- 관련 코드 위치가 불명확하다.
- 여러 module 또는 package에 영향을 준다.
- execution path 또는 data flow를 먼저 이해해야 한다.
- 기존 architecture 또는 convention 조사가 필요하다.
- 탐색 output이 main context를 크게 오염시킬 수 있다.

Explorer는 raw dump가 아니라 relevant files, current flow, existing patterns, constraints, risks, recommended files to modify를 요약한다. 구현은 Main Agent가 담당한다.

## Test/Fix loop

Relevant test 또는 verification이 실패하면 원인을 분석하고 가장 작은 수정 후 재실행한다. Fix iteration은 최대 3회다.

3회 이후에도 실패하면 무한 반복하지 않고 다음을 보고한다.

- failing verification
- 시도한 수정
- 현재 원인 가설
- 남은 blocker
- 사람 판단이 필요한 이유

같은 실패를 명확한 새 evidence 없이 반복 실행한 것은 새 iteration으로 보지 않으며, retry budget을 낭비하지 않는다.

## Reviewer routing

실제 코드나 동작이 변경된 일반적인 개발 Task는 relevant test 후 read-only Reviewer가 검토한다. 다음과 같은 사소한 변경은 behavior risk가 없음을 확인하고 Reviewer를 생략할 수 있다.

- typo 수정
- comment만 변경
- 내용상 위험이 없는 아주 작은 문서 변경

Reviewer는 [`../skills/review/SKILL.md`](../skills/review/SKILL.md)의 원칙을 canonical workflow로 사용한다.

## Review/Fix loop

Critical 또는 High finding이 있으면 Main Agent가 수정하고 relevant test를 다시 실행한 뒤 Reviewer에게 재검토를 요청한다. Review cycle은 최초 review를 포함해 최대 2회다.

Medium/Low finding만으로 무한 polishing하지 않는다. 다만 label과 무관하게 명확한 correctness 또는 큰 실제 위험이 있으면 영향에 따라 처리한다.

한도 내에 Critical/High를 해소하지 못하면 finding, 시도한 수정, 검증 결과, 남은 위험과 사람 판단이 필요한 이유를 보고한다.

## DONE evidence

프로젝트가 지원하는 범위에서 다음을 요구한다.

- relevant build/compile PASS
- relevant tests PASS
- project verification PASS
- reviewer Critical = 0
- reviewer High = 0

실행하지 않은 검증은 PASS로 표현하지 않는다. 실행 가능한 검증이 없거나 Reviewer를 합리적으로 생략했다면 그 이유와 미검증 영역을 명시한다.

## 즉시 사람에게 반환하는 조건

- 필요한 권한이나 승인이 없다.
- 요구사항에 중대한 모순이 있다.
- 사용자 소유 데이터나 설정을 위험하게 만들 수 있다.
- 외부 상태 변경이나 사용자의 선택 없이는 진행할 수 없다.
- Test/Fix 또는 Review/Fix 한도를 소진했다.
