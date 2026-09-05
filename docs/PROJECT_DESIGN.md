# Agent Engineering Kit — 설계 기준 v0.2

## 목적

Codex를 실제 개발에 빠르고 안정적으로 사용하는 개인 표준 환경을 Git으로 관리하고 재사용한다. 특정 애플리케이션이나 framework를 구현하는 저장소가 아니다.

성공은 사람의 반복 개입, 직접 수정, 회귀, 재작업과 전체 완료 시간이 줄고 결과 품질이 유지·향상되는 것이다. Agent 수, 규칙 수, 생성 코드량, 자동화율 자체를 목표로 삼지 않는다.

## v0.2의 결정

관련된 세 Skill을 공식 Codex 플러그인 하나로 배포한다. 기존 Skill 내용을 유지하면서 설치·업데이트 단위를 통일한다. 실행은 Codex 기본 도구와 현재 선택된 모델에 맡기며 별도 orchestrator, MCP 서버, Hook 또는 모델 router를 구현하지 않는다.

GPT-6 Astra에 맞춰 자율성·위임·검증 기준을 명확히 하되 모델 이름과 reasoning을 고정하지 않는다. 공식 지원 범위와 실제 환경 검증을 구분한다. [Astra 기준과 평가 방법](astra-baseline.md)은 모델 운영 참고이며 추가 runtime gate를 만들지 않는다.

## 책임과 실행 기준

| 위치 | 책임 |
| --- | --- |
| `.codex-plugin/plugin.json` | 플러그인 metadata와 Skill payload 경로 |
| `skills/implement/SKILL.md` | 작업 진행, 위임, 재시도 상한, 최종 검증과 DONE 실행 기준 |
| `skills/review/SKILL.md` | 리뷰 방법, 근거와 finding 형식의 단일 기준 |
| `skills/bootstrap-project/SKILL.md` | 새 프로젝트 준비와 제품 구현 전 명시적 단계 요청 |
| `global/AGENTS.md` | 짧은 개인 개발 원칙; 별도 설치 |
| `.codex/agents/*.toml` | read-only Reviewer/Explorer 설정; 별도 설치 |
| Project AGENTS와 context | 프로젝트별 기술, 범위, 승인·금지 조건과 실제 검증 명령 |
| `scripts/*`, `verify.sh`, `tests/*` | 설치 소유권 보존과 재현 가능한 구조·동작 검증 |

설계 문서는 범위와 정책 의도를 정의한다. 실행 규칙을 다시 복제하지 않고 Skill을 참조한다. 설치된 Skill은 이 문서를 읽지 않아도 실행할 수 있어야 한다. 기존 사용자 지시와 명시적 승인 조건을 문서 계층 정리로 약화하지 않는다.

## 자율성과 품질 계약

- 요청·기존 대화·프로젝트 정보에서 목표를 파악하고, 사소하며 되돌릴 수 있는 선택은 기존 pattern으로 해결한다.
- 명시적인 승인 요건과 금지 사항을 유지한다. 이미 유효한 승인은 다시 묻지 않되, 검토 후 새 요청 등 시점이 명시된 조건을 건너뛰지 않는다.
- 승인이나 정보가 없는 단계만 보류한다. 그 단계에 의존하지 않는 승인 범위 작업을 계속하고 구체적인 결과와 남은 조건을 보고한다.
- 일반 동작 변경은 독립 리뷰를 거친다. 큰 탐색은 좁은 read-only 작업으로 분리하고 Main Agent는 독립적으로 유용한 일을 진행한다.
- 테스트는 변경 규모와 위험에 맞춘다. 동일 상태에서 이미 통과한 검증을 이유 없이 반복하지 않는다.
- retry 상한을 단계 이동이나 이름 변경으로 초기화하지 않는다. 최종 검증 실패와 수정 후 재검토도 기존 한도 안에서 처리한다.
- 완료 여부는 최종 변경에 대한 evidence로 판단한다. 실패·미실행·검토 불가를 PASS나 zero finding으로 표현하지 않는다.

구체적 조건과 한도는 [implement](../skills/implement/SKILL.md)의 실행 기준을 따른다. Bootstrap 이후 제품 구현은 [bootstrap-project](../skills/bootstrap-project/SKILL.md)에 지정된 사용자 검토 후 요청을 유지한다.

## 플러그인과 companion 경계

Skills-only 플러그인은 Skill을 제공한다. Global AGENTS나 custom agent TOML이 플러그인 설치만으로 활성화된다고 가정하지 않는다. prose로 read-only를 요청하는 것과 sandbox가 쓰기를 제한하는 것은 다르다. 상위 세션의 실시간 권한 override가 custom-agent 기본값보다 우선할 수 있으므로 실제 runtime 권한을 확인하며, 격리가 필요하면 별도의 명시적 read-only Codex 세션을 사용한다.

개인 개발 기본 환경은 다음 두 구성이다.

1. Codex가 설치하고 갱신하는 `agent-engineering-kit` 플러그인.
2. 개인 전역 지침과 sandbox가 지정된 Reviewer/Explorer companion 설정.

설치와 업데이트 script의 기본값은 companion만 관리한다. Global AGENTS는 symlink, custom agent는 일반 TOML 파일과 마지막 설치 digest를 사용한다. 사용자 변경이 없을 때만 관리 파일을 갱신한다. 직접 Skill symlink는 `--legacy`에서만 설치한다. 플러그인 활성화 후 legacy Skill 링크를 계속 재생성하지 않는다. 적절한 read-only Reviewer가 없으면 필수 독립 리뷰의 완료를 주장하지 않는다.

현재 모델을 상속한다. Astra 사용은 운영 권장 사항이며, 다른 모델을 선택했다는 이유로 작업을 차단하지 않는다. API의 async tool calling이나 steering 기능을 플러그인이 직접 추가한다고 주장하지 않는다.

## 소유권과 전환

기존 사용자 파일·다른 저장소의 링크·깨진 링크도 자동 덮어쓰거나 삭제하지 않는다. 등록과 설치는 공식 Codex 기능을 사용한다. 원본 저장소와 설치 캐시를 구별한다.

v0.1에서 전환할 때는 플러그인 설치 성공 후 이 저장소를 정확히 가리키는 세 Skill 링크만 백업해 중복 노출을 해소한다. Global AGENTS와 agent 정책은 유지한다. 기존 Kit 소유 agent 링크는 백업 후 일반 파일로 전환한다. 다른 소유자의 파일이 있으면 영향받는 단계만 보류한다. 상세 순서와 복구는 [plugin-migration.md](plugin-migration.md)를 따른다.

## 검증

- `sh verify.sh`: 사용자 환경을 건드리지 않는 source·installer 검사.
- 공식 plugin/Skill validator: metadata와 패키징 검사.
- `codex plugin add`와 목록: 실제 설치 결과 확인.
- 새 Codex 작업: namespaced Skill 발견과 대표 요청 실행 확인.
- 실제 read-only agent 실행: runtime 격리 확인. TOML parse나 CLI 설치만으로 대체하지 않는다.

설치 충돌, 재실행, companion/legacy 구분은 임시 경로에서 테스트한다. bootstrap의 빈 verify template는 성공을 반환하지 않아야 한다.

## Stable과 Experimental

v0.2 Stable은 plugin 배포, 세 Skill, companion 지침과 두 read-only agent, bounded fix/review, 프로젝트별 실제 검증이다. 널리 검증된 품질 pattern은 합리적인 기본값으로 사용한다.

개인 특화 자동화는 반복 문제, 기존 방법의 한계, 적용 범위, 비용, 종료·비활성화 방법과 실제 사례를 설명할 수 있을 때만 추가한다. Planner, parallel writers, Graph, 장기 자율 실행 등은 자동으로 승격하지 않는다. [Experimental](../experimental/README.md) 후보는 실제 작업에서 효과와 비용을 확인한다.

한 번의 경험을 Global rule로 승격하지 않는다. 의미 있는 실패·반복 개입·개선만 [실험 기록](experiments/README.md)에 남기고, 여러 작업에서 확인된 개선만 지속 정책 후보로 삼는다. 기술 중립성과 최소 일관된 변경 원칙은 유지한다.
