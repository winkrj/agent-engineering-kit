# Repository Guidance

- `docs/PROJECT_DESIGN.md`를 프로젝트의 Source of Truth로 사용한다.
- 새로운 AI 기술을 유행이나 존재 자체를 이유로 추가하지 않는다.
- Stable과 Experimental을 명확히 구분한다.
- 실제 반복 문제가 없는 규칙을 Global guidance에 추가하지 않는다.
- Project-specific 경험을 성급하게 Global rule로 승격하지 않는다.
- 널리 검증되고 Codex가 공식 지원하는 일반 개발 품질 패턴은 합리적인 Stable 기본값으로 채택할 수 있다.
- 개인 환경에 특화된 자동화는 적용 범위, 비용, 종료 조건, 실제 검증 사례, 비활성화 방법을 확인한다.
- 변경 후 관련 script와 안전 경로를 검증한다.
- 설치 과정에서 기존 사용자 설정을 덮어쓰거나 임의로 삭제하지 않는다.
- 문서와 실제 동작이 다르면 실제 동작을 확인하고 문서를 바로잡는다.
- 높은 Agent Engineering Level 자체를 목표로 하지 않고 Task에 필요한 최소 Level을 사용한다.
- v0.2 workflow의 단계 보류, retry 한도와 DONE evidence는 `skills/implement/SKILL.md`를 실행 기준으로 삼는다. `docs/development-workflow.md`는 그 기준을 설명하는 문서이며 별도 실행 요건을 추가하지 않는다.

- 변경 후 `sh verify.sh`로 source와 설치 안전 경로를 검사한다. 플러그인 배포 변경은 공식 validator와 실제 설치도 확인하고, 새 작업의 Skill 발견·sandbox 실행과 정적 검증을 구분한다.

세부 workflow는 관련 Skill에 둔다.
