# Changelog

이 프로젝트의 중요한 변경 사항을 기록한다.

## [Unreleased]

### Added

- v0.2 skills-only Codex 플러그인 manifest와 개인 marketplace 전환·복구 문서
- 사용자 환경을 변경하지 않는 `verify.sh`와 설치 소유권·패키지 경계 테스트
- 공식 Astra 기준과 실제 작업 비교 항목; 성능 향상은 미측정으로 구분

### Changed

- 실제 Astra 실행에서 거부된 custom-agent symlink를 백업 후 일반 파일로 전환하고 digest로 사용자 수정 보호

- 설치·업데이트·doctor 기본값을 companion 전용으로 변경하고 기존 Skill 설치는 `--legacy`로 보존
- 구현 Skill의 유용한 독립 탐색, 사용자 steering 반영과 플러그인 내부 review 경로를 명시
- 모델을 고정하지 않는 플러그인 중심 설계와 사용 문서로 갱신

- 동일 실패의 수정–재검증 계산과 단계 이동 시 한도 유지 기준을 명시
- 최종 검증 실패 후 남은 한도 내 수정·재검토와 최종 변경 기준 DONE evidence를 명시
- Reviewer의 중복 checklist를 Skill 사용 불가 시에만 적용하는 fallback으로 한정
- 프로젝트 template의 승인 범위에 시점과 기존 승인 유효 여부를 포함

## [0.1.0] - 2026-08-09

### Added

- repository와 사용자 전역 범위를 위한 최소 `AGENTS.md` guidance
- `implement`, `review`, `bootstrap-project` Stable Skills
- 프로젝트별 guidance, context, verification 시작 template
- 충돌 방지형 symlink 설치와 업데이트 script
- Codex, 설치 link, repository 필수 파일을 확인하는 doctor script
- 설계 원칙, 실험 기록 형식, Experimental 승격 정책 문서
- 제공된 프로젝트 설계 기준서 v0.1 원문을 Source of Truth로 반영
- Stable baseline을 Reviewer, 조건부 Explorer, bounded Test/Fix와 Review/Fix workflow로 확장
- Stable development workflow와 Codex custom agent definitions 추가
- IntelliJ와 macOS 개인 metadata를 제외하는 root `.gitignore` 추가
- 설치된 `implement` Skill이 repository 문서 경로 없이 독립 실행되도록 hardening
- Custom agent 설치 후 실제 spawn/read-only smoke test 절차 문서화
