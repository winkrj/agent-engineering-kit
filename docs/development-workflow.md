# Stable Development Workflow

이 문서는 일반적인 코드 변경에 적용하는 v0.2 workflow의 안내다. [`PROJECT_DESIGN.md`](PROJECT_DESIGN.md)는 Kit의 설계 기준이며, 단계 보류·retry 한도·DONE evidence의 실행 기준은 [`implement` Skill](../skills/implement/SKILL.md)이다. 이 문서는 별도 승인이나 검증 요건을 추가하지 않는다. 설치된 Skill은 이 문서를 읽지 않아도 독립적으로 동작한다.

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

## 적용 지침

- 목표 파악, 명확화, 승인에 의존하는 단계의 보류: [`implement` §1](../skills/implement/SKILL.md#1-understand)
- 직접 탐색과 read-only Explorer 선택: [`implement` §2](../skills/implement/SKILL.md#2-explore)
- 동일한 실패에 대한 Test/Fix 한도와 남은 작업 처리: [`implement` §5](../skills/implement/SKILL.md#5-test-and-bounded-fix-loop)
- 독립 Reviewer와 허용되는 생략 조건: [`implement` §6](../skills/implement/SKILL.md#6-independent-review)
- Review/Fix 한도와 해결되지 않은 Critical/High 처리: [`implement` §7](../skills/implement/SKILL.md#7-bounded-review-fix-loop)
- 최종 검증 실패 후 복귀, 수정 후 재검토, 검증 결과 재사용, DONE evidence, 생략·미실행 상태: [`implement` §8](../skills/implement/SKILL.md#8-final-verification-and-diff-review)

Review 방법과 finding 기준은 [`review` Skill](../skills/review/SKILL.md)이 관리한다. 새 프로젝트 준비와 그 이후 제품 구현의 명시적 요청 경계는 [`bootstrap-project` Skill](../skills/bootstrap-project/SKILL.md)이 관리한다.
