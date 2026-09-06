# Agent Engineering Kit

Codex에서 구현, 리뷰, 새 프로젝트 준비에 사용하는 절차를 모은 개인 개발 플러그인이다. 요청 범위를 확인하고, 관련 검증과 별도 리뷰를 거쳐 결과를 정리하는 방식을 여러 프로젝트에서 재사용한다.

v0.2에서는 기존 Skill을 Codex 플러그인 패키지로 묶었다. Codex가 계획과 실행을 맡고, Kit은 작업 범위와 승인·검증·완료 기준을 제공한다. 별도 실행 엔진, MCP 서버, Hook, 모델 라우터는 포함하지 않는다.

## 제공하는 것

| 구성 | 역할 | 적용 범위 |
| --- | --- | --- |
| `implement` Skill | 요청한 변경을 관련 검증과 독립 리뷰까지 완료 | 기능, 버그 수정, 동작 변경 |
| `review` Skill | 근거가 있는 결함과 회귀 위험을 읽기 전용으로 검토 | 리뷰 요청, 독립 Reviewer |
| `bootstrap-project` Skill | 요구사항에 맞는 저장소와 실제 검증 명령 준비 | 새 프로젝트; 제품 구현은 결과 검토 후 별도 요청 |
| Global AGENTS | 짧은 개인 개발 원칙 | 별도 companion 설치 |
| Reviewer / Explorer 설정 | 독립 리뷰와 복잡한 탐색의 읽기 전용 경계 | 별도 companion 설치 |

플러그인으로 설치되는 것은 세 Skill이다. Global AGENTS와 Reviewer/Explorer 설정은 아래 companion 설치로 별도 적용한다. 배포 원본은 저장소 루트의 `.codex-plugin/plugin.json`과 `skills/`이며, Skill을 다른 디렉터리에 복제해 관리하지 않는다.

## Astra에 맞춘 운영

GPT-6 Astra의 공식 가이드는 명확한 자율성, 작업 중 요구 변경 반영, 구체적인 위임 기준, 작업 규모에 맞는 검증을 권장한다. Kit은 이미 정해진 선택을 다시 묻지 않고, 막힌 단계 밖의 승인된 작업을 계속하며, 최종 검증 실패를 남은 수정·리뷰 한도 안에서 처리한다.

Astra를 어려운 설계·구현 작업의 기준 모델로 사용하되 플러그인에서 모델이나 최대 reasoning을 강제하지 않는다. 현재 선택된 모델과 설정을 사용한다. 효율 개선은 [대표 작업 비교 기준](docs/astra-baseline.md)에 따라 확인할 항목이다. 현재 기록에는 설치·역할 호출 확인이 있지만 전체 개발 성능 비교는 아직 미실행이다.

## 설치

### 1. 공식 플러그인 등록과 설치

저장소를 내려받은 뒤 Codex의 내장 `$plugin-creator`에 다음을 요청한다.

```text
이 저장소의 기존 agent-engineering-kit 플러그인을 personal marketplace에 등록해줘.
기존 manifest와 skills를 다시 생성하거나 덮어쓰지 말고,
현재 저장소를 배포 원본으로 사용해줘.
```

기본 personal marketplace는 `~/.agents/plugins/marketplace.json`이다. 그 파일의 `./plugins/agent-engineering-kit` source는 `~/plugins/agent-engineering-kit`를 가리켜야 한다. 원본 저장소를 그 경로에 두거나, 기존 파일과 충돌하지 않는 링크로 연결한다. 기본 personal marketplace에는 `codex plugin marketplace add`가 필요하지 않다.

등록된 marketplace 이름이 `personal`이면 다음으로 설치한다. 다른 이름이 이미 있다면 실제 이름을 사용한다.

```sh
codex plugin add agent-engineering-kit@personal
codex plugin list
```

이 저장소는 plugin source이며 별도 marketplace 저장소가 아니다. GitHub URL에 `plugin marketplace add`를 바로 실행하지 않는다. 로컬 변경은 GitHub에 push되기 전까지 원격 배포되지 않는다.

### 2. 개인 정책과 읽기 전용 agent 지원

이 단계는 전역 지침과 agent 설정을 사용자 환경에 설치한다. 플러그인의 Skill만 사용할 때는 필수 단계가 아니며, 아래 충돌 처리와 적용 범위를 확인한 뒤 원본 저장소에서 실행한다.

```sh
./scripts/install.sh
./scripts/doctor.sh
```

기본값은 `--support-only`다. Global AGENTS는 링크로 연결하고 Reviewer/Explorer는 일반 TOML 파일로 설치한다. Skill은 플러그인으로 관리한다. 충돌하는 사용자 파일이나 다른 링크는 덮어쓰거나 삭제하지 않는다. 기존 개인 정책을 별도로 관리한다면 자동 병합하지 않고 필요한 조건을 검토한다. Kit 소유의 기존 agent symlink는 `.aek-state/*.legacy-link`로 백업한다. 설치 상태에 기록된 파일과 현재 내용이 같을 때만 agent 업데이트를 허용하며, 사용자가 수정한 파일은 보존하고 충돌로 보고한다.

플러그인 단독 설치도 Skill을 제공하지만, 읽기 전용 agent 격리를 보장하지 않는다. 일반 동작 변경의 독립 리뷰가 필요한데 적절한 agent가 없으면 그 제한과 미완료 조건을 보고해야 한다. 상위 세션의 실시간 권한 설정이 custom-agent 기본값보다 우선할 수 있다. 격리가 필수라면 실제 runtime 권한을 확인하거나 지원되는 Codex의 별도 `--sandbox read-only` 검토 세션을 사용한다. TOML 값이나 편집하지 않았다는 결과만으로 쓰기 차단을 입증하지 않는다.

### 3. 새 작업에서 확인

새 Codex 작업을 열어 플러그인의 세 Skill을 확인한다. 기존 작업에는 이전 Skill 목록이 남을 수 있다. 명시적으로 `agent-engineering-kit` 플러그인을 선택하고 구현 또는 리뷰를 요청한다.

CLI 설치 성공, Skill 발견, 실제 읽기 전용 agent 실행은 서로 다른 검증이다. 확인하지 않은 단계를 통과했다고 보고하지 않는다.

## v0.1에서 전환

기존 standalone Skill과 플러그인 Skill을 동시에 노출시키지 않도록 [전환과 복구](docs/plugin-migration.md)를 따른다. 먼저 플러그인 설치와 패키지를 확인하고, 이 저장소를 정확히 가리키는 기존 Skill 링크 3개만 백업한다. Global AGENTS와 읽기 전용 agent 정책은 유지한다. 기존 agent symlink는 지원 설치가 백업 후 일반 파일로 전환한다.

## 업데이트

저장소 변경 후 `sh verify.sh`를 실행한다. 내장 `$plugin-creator`에 기존 personal 플러그인 갱신을 요청하면 manifest cachebuster와 재설치를 처리할 수 있다. 플러그인 캐시는 symlink처럼 실시간으로 바뀌지 않는다.

```sh
./scripts/update.sh
codex plugin add agent-engineering-kit@personal
```

`update.sh`는 전역 지침 링크와 변경 이력을 확인한 companion agent 파일만 관리한다. Skill 내용 갱신은 버전/cachebuster 변경과 Codex 재설치가 필요하며, 새 작업에서 사용한다.

## 개발과 검증

지원 설정 설치·업데이트에는 Python 3가, 개발 검증에는 Python 3.11 이상과 Git이 필요하다. 플러그인 Skill 사용 자체에는 Python dependency나 API key가 필요하지 않다.

```sh
sh verify.sh
```

이 명령은 shell 문법, 패키지 경계, 읽기 전용 agent 설정, 격리된 경로에서의 설치·충돌 보존·재실행, diff 공백 오류를 검사한다. 사용자 환경은 바꾸지 않는다. 공식 `plugin-creator` validator와 실제 Codex 설치는 별도 검증이다.

기존 설치 방식이 필요할 때만 `install.sh --legacy`, `update.sh --legacy`, `doctor.sh --legacy`를 사용한다. 이는 플러그인 제거 후 복구용이며 기본 경로가 아니다. 테스트용 설치 위치는 `AEK_CODEX_HOME`, `AEK_SKILLS_HOME`, `AEK_AGENTS_HOME`으로 지정할 수 있다.

설계 기준은 [PROJECT_DESIGN.md](docs/PROJECT_DESIGN.md), 실행 규칙은 [implement Skill](skills/implement/SKILL.md), 리뷰 기준은 [review Skill](skills/review/SKILL.md)이다. 특정 framework, 추가 agent, 장기 자동화는 실제 반복 문제가 입증될 때만 검토한다.

## 공식 근거

- [GPT-6 Astra 가이드](https://developers.openai.com/api/docs/guides/latest-model)
- [플러그인 제작](https://learn.chatgpt.com/docs/build-plugins)
- [플러그인 패키징](https://developers.openai.com/plugins/build/plugins)
