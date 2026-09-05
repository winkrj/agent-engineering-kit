# 플러그인 전환과 복구

이 문서는 설치 작업용이며 일반 구현 Skill의 runtime 의존성이 아니다.

## 전환 순서

1. 원본 repository의 기존 변경과 현재 링크를 확인하고 보존한다.
2. `.codex-plugin/plugin.json`을 공식 validator로 검사하고 `sh verify.sh`를 실행한다.
3. 내장 `$plugin-creator`로 기존 manifest를 보존하며 기본 personal marketplace에 새 항목을 등록한다. source `./plugins/agent-engineering-kit`는 `~/plugins/agent-engineering-kit`의 실제 repository 또는 그 링크로 연결한다. 다른 파일이 점유하면 덮어쓰지 않는다.
4. marketplace의 실제 이름을 확인한 뒤 `codex plugin add agent-engineering-kit@personal`을 실행한다. 설치 실패 시 기존 Skill 링크를 변경하지 않는다.
5. CLI 설치 결과와 설치 캐시에 세 Skill이 포함됐는지 확인한다.
6. `~/.agents/skills/implement`, `review`, `bootstrap-project`가 symlink이고 `readlink`가 이 repository의 대응 `skills/<name>` 절대 경로와 정확히 같을 때만 각각 백업 위치로 이동한다. 일반 파일, 다른 링크, 다른 경로는 수정하지 않는다. 원래 경로·대상·백업 경로를 기록한다.
7. `./scripts/install.sh`로 지원 설정을 설치한다. Global AGENTS 링크는 유지하며, Kit 소유 Reviewer/Explorer 링크는 agent 디렉터리의 `.aek-state/*.legacy-link`로 백업한 뒤 일반 TOML 파일로 전환한다. `.aek-state/*.json`의 마지막 설치 digest와 현재 파일이 다르면 업데이트가 사용자 수정을 보존한다. `./scripts/doctor.sh`는 이 companion 설정만 검사한다.
8. 새 Codex 작업에서 플러그인 Skill 발견과 실제 Reviewer/Explorer 실행을 확인한다. 실패하면 아래 복구 절차를 따른다.

설치 캐시에서 파일을 확인하는 것은 모델이 새 작업에서 Skill을 선택하거나 sandbox를 사용하는 것과 다르다. 결과 보고에서 이 검증들을 구분한다.

## 업데이트

플러그인 cache는 소스 수정만으로 즉시 바뀌지 않는다. 내장 `$plugin-creator`의 기존 플러그인 업데이트 절차를 사용해 source manifest의 cachebuster를 갱신하고 실제 marketplace에서 재설치한다. 기존 marketplace 파일을 덮어쓰거나 새 항목으로 중복 등록하지 않는다.

`./scripts/update.sh`는 Global AGENTS 링크와 사용자 변경 여부를 확인한 companion agent 파일만 관리한다. Skill을 직접 편집해 두고 update script만 실행하면 플러그인에 반영되지 않는다. 갱신 후 새 작업에서 사용한다.

## 복구

1. Codex에서 이 플러그인을 제거하거나 비활성화한다. CLI 제거는 `codex plugin remove agent-engineering-kit@personal`이며 marketplace 이름은 실제 등록값을 사용한다.
2. 원래 Skill 경로가 비어 있고 백업 링크의 대상이 기록과 같을 때만 링크를 원래 위치로 복구한다. 점유된 경로는 덮어쓰지 않는다.
3. 백업이 없으면 원본 저장소에서 `./scripts/install.sh --legacy`로 복구할 수 있다. 충돌 시 그대로 보고하며 임의 삭제하지 않는다.
4. `./scripts/doctor.sh --legacy`와 새 Codex 작업으로 복구를 확인한다.

Global AGENTS와 custom agents를 유지하므로 복구 시 승인 정책과 읽기 전용 설정을 다시 만들 필요가 없다. 캐시를 수동 삭제하거나 전역 config 전체를 복원하지 않는다.

Agent의 기존 symlink 백업은 원본 기록 보존용이다. 현재 실행 환경에서 symlink를 복구하면 역할 로드 실패가 재발할 수 있으므로, 일반 파일과 읽기 전용 정책을 유지한다.
