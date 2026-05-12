# CLAUDE.md 표준 양식

새 프로젝트마다 이 양식으로 CLAUDE.md를 생성한다. 변수는 `<>` 표시.

```markdown
# CLAUDE.md - <PROJECT-NAME>

## 프로젝트 개요

<한 문단으로 프로젝트가 무엇이고 왜 만드는지>

## 사용자 핵심 철학

이 프로젝트는 다음 원칙을 모든 결정에서 우선한다:

- 완벽보다 속도 — Phase 1은 작동하는 MVP로 시작, 완벽함은 나중
- 의존보다 독립 — 외부 LLM/DB 의존 없이 로컬 단독 실행 가능
- 작음보다 큰 스케일 — 인터페이스화로 확장 시 추가만 하면 되도록

## Phase 0 강제 게이트

GitHub Actions에서 push마다 자동 검사. 실패하면 main에 merge 불가.

| Gate | Tool | 역할 |
|---|---|---|
| Lint | ruff check | 코드 스타일 + 보안 |
| Format | ruff format --check | 일관된 포맷 |
| Type | mypy --strict | 정적 타입 검사 |
| Architecture | import-linter | 도메인 레이어 격리 |
| Test | pytest --cov | 70% 이상 커버리지 |
| Security | pip-audit, gitleaks | CVE + 시크릿 |

## main vs PR 정책

- **main 브랜치**: 모든 게이트 엄격 (실패 = merge 차단)
- **PR**: 게이트는 경고만 (continue-on-error)
- **보안 게이트**: PR에서도 엄격 (시크릿은 즉시 차단)

## 도메인 레이어 규칙

import-linter가 강제하는 것:

1. `domain/`은 `application/`, `infrastructure/`, `api/` 어느 것도 import 금지
2. `domain/`은 fastapi, sqlalchemy, httpx, redis 등 framework 의존 금지
3. infrastructure 모듈끼리 직접 의존 금지 (interface 통해서만)

## 게이트 실패 시 절차

1. `gh run view --log-failed` 로그 확인
2. 로컬에서 동일 명령 재현 (`ruff check .` 등)
3. 수정 후 commit (pre-commit hook이 다시 검증)
4. push → Actions 재실행

## 디렉토리 구조

```
src/<snake_name>/
├── domain/            # 순수 도메인. framework 의존 금지
├── application/       # Use cases, ports (interfaces)
├── infrastructure/    # 외부 어댑터 (DB, API, 룰엔진)
└── api/               # FastAPI 라우터 + Pydantic 스키마

tests/
├── unit/              # 도메인 단위 테스트
├── integration/       # infra + DB 통합 테스트
└── e2e/               # API 엔드포인트 테스트
```

## Phase 범위

### Phase 1 (현재 — MVP)

- <구체적 기능 1>
- <구체적 기능 2>
- 1시간 내 첫 push가 CI 통과해야 함

### Phase 2 (다음)

- <확장 기능 1>
- <확장 기능 2>

### Phase 3+ (나중)

- <장기 목표>

## 실행 방법

로컬 개발:
```bash
pip install -e ".[dev]"
pre-commit install   # 선택
```

게이트 로컬 검증 (push 전):
```bash
ruff check . && ruff format --check . && mypy --strict src && lint-imports && pytest
```

API 실행:
```bash
uvicorn src.<snake_name>.api.main:app --reload
```
```
