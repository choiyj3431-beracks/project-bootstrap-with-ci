# project-bootstrap-with-ci

Claude 스킬: **새 프로젝트를 한 마디로 시작**하는 7단계 자동화 도구.

> "AI가 수백 번 재작성해도 안 무너지는 구조"를 목표로 한 deterministic harness 기반 부트스트랩.

## 무엇을 하나

채팅에 `X 프로젝트 시작해줘` 한 마디만 입력하면 Claude가 자동으로:

1. **설계 학습 및 정리** — 메모리/첨부파일에서 컨텍스트 수집, MVP 범위 확정
2. **CLAUDE.md 작성** — AI 컨텍스트 문서를 코드보다 먼저
3. **사용자 확인** — 코드 생성 전 진행 여부 게이트
4. **코드 골격 생성** — Phase 0 harness 통과 보장하는 최소 코드 포함
5. **PowerShell 자동화** — bootstrap.ps1로 GitHub repo 자동 생성 + push
6. **CI 결과 확인** — GitHub Actions 8게이트 통과 검증
7. **다음 단계 안내** — Claude Code CLI로 이어가기

## 핵심 철학

| 원칙 | 의미 |
|---|---|
| 완벽보다 속도 | Phase 1은 1시간 내 통과 가능한 MVP 범위로 제한 |
| 의존보다 독립 | 외부 LLM/DB 의존 없이 로컬 단독 실행 가능한 구조부터 |
| 작음보다 큰 스케일 | 인터페이스화로 확장 시 추가만 하면 되도록 |

## Phase 0 강제 게이트 (8개)

[ci-harness-template](https://github.com/choiyj3431-beracks/ci-harness-template)을 사용해 GitHub Actions에서 push마다 자동 검사:

### Python
- `ruff check` — 코드 스타일 + 보안
- `ruff format --check` — 포맷팅
- `mypy --strict` — 정적 타입 검사
- `import-linter` — 헥사고날 도메인 격리
- `pytest --cov` — 70% 이상 커버리지
- `pip-audit` — 의존성 CVE

### TypeScript
- `prettier --check`
- `eslint`
- `tsc --noEmit`
- `vitest`
- `npm audit`

### Security (모든 PR에서 엄격)
- `gitleaks` — HIRA/Anthropic/OpenAI 키 패턴 포함 시크릿 스캔

### main vs PR 정책
- **main**: 모든 게이트 엄격 (실패 = merge 차단)
- **PR**: 보안 외 게이트는 경고만
- **보안**: PR에서도 엄격 (시크릿은 즉시 차단)

## 설치

### Windows PowerShell

```powershell
mkdir "$env:USERPROFILE\.claude\skills" -ErrorAction SilentlyContinue
git clone https://github.com/choiyj3431-beracks/project-bootstrap-with-ci `
  "$env:USERPROFILE\.claude\skills\project-bootstrap-with-ci"
```

### macOS / Linux

```bash
mkdir -p ~/.claude/skills
git clone https://github.com/choiyj3431-beracks/project-bootstrap-with-ci \
  ~/.claude/skills/project-bootstrap-with-ci
```

### 함께 필요한 것

이 스킬은 [ci-harness-template](https://github.com/choiyj3431-beracks/ci-harness-template)을 활용합니다. 같이 clone하세요:

```powershell
mkdir ~\claudeapp -ErrorAction SilentlyContinue
git clone https://github.com/choiyj3431-beracks/ci-harness-template ~\claudeapp\ci-harness-template
```

## 사용 방법

설치 후 Claude(claude.ai 또는 Claude Code)에서:

| 사용자 발화 | 자동 진행 |
|---|---|
| "patient-risk-api 프로젝트 시작해줘" | 7단계 자동 |
| "X 프로젝트 만들어줘 harness 적용해서" | 7단계 자동 |
| "새 repo 부트스트랩" | 7단계 자동 |
| "GitHub에 올려줘 CI 붙여서" | 7단계 자동 |

## 디렉토리 구조

```
project-bootstrap-with-ci/
├── SKILL.md                          # 217줄, 7단계 워크플로우 정의
├── README.md                         # 이 파일
├── references/
│   ├── claude-md-template.md         # CLAUDE.md 표준 양식
│   ├── troubleshooting.md            # 함정 19개 + 진단 체크리스트
│   └── templates/
│       ├── python-project.md         # Python 골격 (첫 push CI 통과 보장)
│       └── typescript-project.md     # TypeScript 골격
└── assets/
    └── bootstrap.ps1                 # Windows PowerShell 자동화
```

## 누적된 함정 19개

`references/troubleshooting.md`에 실전에서 마주친 모든 함정과 해결책이 정리되어 있습니다.

| 카테고리 | 항목 수 | 예시 |
|---|---|---|
| Windows PowerShell | 7 | `.\` 누락, ExecutionPolicy, Unblock-File, PROFILE, 한글 깨짐 |
| GitHub CLI | 3 | HTTPS vs SSH, org 선택, 로그 만료 |
| CI Yaml | 3 | hashFiles 조건, main/PR 정책, gitleaks fetch-depth |
| Import Linter | 2 | `root_package` 단수, `include_external_packages` |
| 일반 | 4 | 빈 골격 회피, 의존성 fallback, mypy 라이브러리, 시크릿 사후대응 |

스킬을 사용하면서 새로운 함정이 발견되면 troubleshooting.md에 추가됩니다.

## 디렉토리 구조 표준 (생성되는 프로젝트)

### Python (헥사고날 + DDD)

```
src/<snake_name>/
├── domain/            # 순수 도메인. framework 의존 금지
├── application/       # Use cases, ports (interfaces)
├── infrastructure/    # 외부 어댑터 (DB, API, 룰엔진)
└── api/               # FastAPI 라우터 + Pydantic 스키마

tests/
├── unit/              # 도메인 단위
├── integration/       # infra + DB
└── e2e/               # API 엔드포인트
```

### TypeScript (Vertical Slice)

```
src/
├── features/          # 도메인별 수직 분리
│   ├── auth/
│   │   ├── api.ts
│   │   ├── components/
│   │   ├── hooks/
│   │   └── types.ts
│   └── dashboard/
├── shared/            # cross-cutting (UI kit, utils)
└── app/               # routing, providers
```

## 호환 환경

- **OS**: Windows 11 (주), macOS, Linux
- **Shell**: PowerShell 5.1+, bash, zsh
- **Python**: 3.13+
- **Node**: v24+
- **필수 도구**: `git`, `gh` (GitHub CLI), `python`, `node`

## 검증된 PC 환경

이 스킬은 다음 환경에서 검증되었습니다:

| PC | OS | 용도 |
|---|---|---|
| DESKTOP-1U9JF7Q | Windows 11 | 메인 개발 (Ryzen 5 5600, RTX 4060) |
| homepc | Windows 11 | 보조 개발 (GTX 1660 Ti) |

## 관련 프로젝트

- **[ci-harness-template](https://github.com/choiyj3431-beracks/ci-harness-template)** — 이 스킬이 사용하는 CI 템플릿 (Python + TS + Security workflows)

## 기여

이 스킬은 개인 작업 흐름을 위해 만들어졌지만, 동일한 철학을 따르는 사람이라면 누구나 사용할 수 있습니다. 함정이나 개선 사항을 발견하면 issue/PR 환영.

## 라이센스

MIT (개인 학습/업무용 자유 사용)
