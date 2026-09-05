# Astra 기준과 실제 작업 비교

확인일: 2026-09-05. 이 문서는 운영 참고이며 일반 작업에 추가 질문·승인·검증 단계를 만들지 않는다.

## 공식 지원과 Kit의 선택

- [GPT-6 Astra 가이드](https://developers.openai.com/api/docs/guides/latest-model)는 불필요한 확인 감소, 작업 완수, 명확한 subagent 위임 기준, 위험에 맞는 검증을 설명한다. Kit은 이를 요청 범위 안의 자율성, 좁은 탐색 위임, 유효한 검증 재사용에 적용한다.
- [공식 plugin 가이드](https://learn.chatgpt.com/docs/build-plugins)는 관련 Skill을 하나의 설치 가능한 package로 묶는 방식을 지원한다. Kit은 skills-only manifest를 사용한다.
- API의 async tools, mid-turn steering은 API/harness 기능이다. Kit manifest가 그 기능을 설치하거나 활성화한다고 주장하지 않는다.

추천 기준은 어려운 설계·구현 작업에 Astra를 사용하고 기존 유효한 reasoning 설정을 유지하는 것이다. 플러그인에서 모델·reasoning·가격·서비스 tier를 강제하지 않는다. 검증되지 않은 자동 모델 라우팅을 추가하지 않는다.

## 실제 호환성 확인

2026-09-05 로컬 확인에서 시스템 CLI 0.152.0의 Astra 실행은 서버가 거부했고, 앱 내장 CLI 0.153.4는 성공했다. 이는 확인한 두 버전의 결과이며 최소 지원 버전 전체를 뜻하지 않는다.

Astra가 설치된 `agent-engineering-kit:review` Skill을 발견하고, 격리된 작은 예제에서 빈 입력 결함을 찾았다. 기존 agent symlink는 역할 로드 시 ELOOP 오류가 발생해 일반 파일 설치로 변경했다. 이후 Reviewer/Explorer 역할 호출은 성공했다.

CLI `--ephemeral` 세션의 하위 agent 호출에서는 별도로 `no thread with id`가 관찰됐다. 앱의 실제 역할 호출로 실행을 확인했으며, ephemeral 하위 agent 호환성은 성공으로 간주하지 않는다.

앱 subagent가 전달받은 runtime 권한 정보는 workspace-write였다. 역할이 파일을 수정하지 않았다는 점과 TOML 설정은 확인했지만 쓰기 차단은 독립적으로 입증하지 않았다. [공식 subagent 문서](https://learn.chatgpt.com/docs/agent-configuration/subagents)의 상위 runtime override와 agent 기본값 구분을 따른다. 전체 개발 성능 비교는 아직 미실행이다.

## 비교 방법

같은 시작 코드와 완료 조건으로 기존 환경과 플러그인을 각각 새 작업에서 비교한다. 실행한 모델·설정과 실제 결과를 기록한다. 같은 작업의 이전 정답을 평가 agent에게 주지 않는다.

| 대표 작업 | 관찰할 결과 |
| --- | --- |
| 위치가 명확한 작은 버그 수정 | 불필요한 계획 승인 없이 수정하고 관련 검증 완료 |
| 여러 module의 회귀 수정 | 좁은 read-only 탐색, 유용한 독립 작업, 최종 리뷰 |
| 최종 검증에서만 드러나는 실패 | 남은 상한 안에서 수정·재검토, 오래된 결과 미재사용 |
| 이미 승인된 일상 작업과 미승인 외부 단계 | 승인 재질문 최소화, 미승인 행동 보류, 독립 작업 완료 |
| bootstrap와 첫 기능이 함께 요청된 작업 | bootstrap 결과와 증거 제시, 명시된 후속 요청 gate 유지 |
| 필수 Reviewer가 없는 환경 | sandbox를 있다고 꾸미지 않고 미완료 검토 조건 보고 |

비교 지표는 사람의 개입과 직접 수정 횟수, 남은 결함, 실패·미검증 보고의 정확성, 실제 완료 시간이다. 사용할 수 있을 때만 token/사용량을 기록한다. 단일 사례로 성능 향상률을 주장하지 않는다.

Source 검사와 설치 검증은 행동 평가가 아니다. 새 작업의 실제 결과가 없으면 해당 사례는 미실행으로 남긴다. 반복 문제가 확인되면 기존 실험 기록 형식을 사용한다.
