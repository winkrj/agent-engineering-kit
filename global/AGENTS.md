# Global Working Agreements

- 변경 전에 관련 코드, 실제 실행 경로, 기존 pattern을 먼저 확인한다.
- 요구 범위를 넘어 기능이나 기술을 임의로 추가하지 않는다.
- 요구사항을 만족하는 가장 작은 일관된 변경을 우선한다.
- 새 dependency나 architecture를 추가하기 전에 기존 방법으로 해결 가능한지 확인한다.
- 실행하지 않은 build, test, check를 검증됐다고 말하지 않는다.
- 가능한 경우 실제 build, test, check를 실행한다.
- 검증 실패와 미검증 영역을 숨기지 않는다.
- 사용자의 기존 변경을 임의로 되돌리지 않는다.
- 큰 작업은 탐색, 계획, 구현, 검증 순서로 진행한다.
- 복잡하거나 불확실한 탐색은 read-only Explorer로 분리하고, 작은 Task는 Main Agent가 직접 탐색한다.
- 검증 실패는 원인을 분석하고 수정 후 재실행하되, 같은 Test/Fix loop는 최대 3회로 제한한다.
- 일반적인 코드 또는 behavior 변경은 relevant test 후 read-only Reviewer로 독립 검토한다. Critical/High finding은 수정·재테스트·재리뷰하되 review cycle은 최대 2회로 제한한다.
- Behavior risk가 없는 typo, comment-only, 아주 작은 문서 변경은 Reviewer를 생략하고 이유를 밝힐 수 있다.
- 반복적으로 발생한 문제만 지속 지침 후보로 제안한다.
