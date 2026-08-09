# Experimental

Experimental은 단순히 새로운 기술을 뜻하지 않는다. 현재 표준 개발 흐름에 필요한지 불명확하거나 운영·coordination 비용이 큰 기술을 뜻한다.

v0.1의 Reviewer, 조건부 Explorer, 최대 3회 Test/Fix, 최대 2회 Review/Fix는 Stable이며 이 목록에 포함하지 않는다.

## 현재 후보

- planner subagent
- specialist DB / architecture / security agents
- parallel implementers
- parallel write workflows
- graph orchestration
- Agents SDK orchestration
- MCP-based advanced workflows
- long-running autonomous workflows
- automatic task classifier / router
- automatic Harness self-evolution
- sophisticated eval optimizer

## 검토 절차

```text
Repeated need or clear opportunity
→ Experimental implementation
→ Real Project Task
→ Observe speed, quality, token cost, and coordination cost
→ Keep / Modify / Reject
→ Revalidate
→ Stable promotion when justified
```

실험 전에 해결할 문제, 기존 Stable baseline이 부족한 이유, 적용 범위, 관찰할 signal, 늘어나는 관리 복잡도, 종료 및 비활성화 조건을 기록한다. Stable 승격 시 이유를 CHANGELOG에 남긴다.
