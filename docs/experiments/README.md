# Experiment Notes

실제 프로젝트의 모든 작업을 측정하지 않는다. AI 사용에서 의미 있는 실패, 반복적인 사람 개입, 눈에 띄는 개선 또는 새로운 pattern이 관찰될 때만 기록한다.

필요하면 이 directory에 날짜와 주제를 포함한 Markdown 파일을 추가한다.

```markdown
# Experiment: <short title>

Project:
Task:
Kit version:

## Observed behavior

## Human intervention

## Why it mattered

## Classification

<!-- Choose the relevant classification. -->

- project-specific
- framework-specific
- global
- deterministic verification candidate
- agent candidate
- loop candidate
- no change

## Decision
```

가능하면 관찰과 해석을 구분하고 사람의 직접 수정과 재작업, 실행한 검증 또는 재현 조건을 함께 기록한다.

Experimental 구현은 실제 Project Task에서 사용하고 효과와 비용을 관찰한 뒤 Keep, Modify, Reject 중 하나를 결정한다. 다른 Task에서 다시 검증한 뒤에만 Stable로 승격하며, 승격 이유를 CHANGELOG에 기록한다.
