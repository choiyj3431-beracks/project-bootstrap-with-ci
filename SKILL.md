---
name: project-bootstrap-with-ci
description: 새 프로젝트를 시작할 때 ① 설계 정리 → ② CLAUDE.md 작성 → ③ 사용자 확인 → ④ Phase 0 deterministic harness가 포함된 코드 골격 생성 → ⑤ GitHub repo 자동 생성 + push → ⑥ GitHub Actions로 CI 자동 실행 → ⑦ 결과 확인까지 7단계를 자동 진행하는 스킬. 사용자가 "프로젝트 시작", "프로젝트 부트스트랩", "새 repo 만들어줘", "X 프로젝트 만들어줘", "harness 적용해서 시작", "GitHub에 올려줘", "CI 붙여서 시작" 등을 언급하면 반드시 이 스킬을 사용하라. 사용자의 핵심 철학(완벽보다 속도/의존보다 독립/작음보다 큰 스케일)과 deterministic harness 원칙(ruff + mypy --strict + import-linter + pytest + pip-audit + gitleaks)을 항상 적용한다. Python, TypeScript, 둘 다 모두 지원. Windows PowerShell + bootstrap.ps1 자동화 스크립트와 연동. 단순 코드 생성이 아니라 "AI가 수백 번 재작성해도 안 무너지는 구조"를 만드는 것이 목표.
---

# Project Bootstrap with CI Harness

새 프로젝트의 처음부터 끝까지를 자동화하는 스킬. 메모리에 저장된 사용자 환경(homepc / DESKTOP-1U9JF7Q, ~/claudeapp/, choiyj3431-beracks GitHub 계정, ci-harness-template 위치)을 활용해 마찰 없이 진행한다.

## 핵심 원칙

이 스킬은 단순한 boilerplate 생성기가 아니다. 사용자의 다음 철학을 모든 단계에서 강제한다:

- **완벽보다 속도**: Phase 1은 1시간 내 통과 가능한 MVP 범위로 제한
- **의존보다 독립**: 외부 LLM/DB 의존 없이 로컬 단독 실행 가능한 구조부터
- **작음보다 큰 스케일**: 인터페이스화로 확장 시 추가만 하면 되도록

CLAUDE.md, GitHub repo, CI workflow, harness 게이트가 모두 함께 가야 의미가 있다. 하나만 빠지면 "AI가 수백 번 고쳐도 안 흔들리는 구조"가 깨진다.

## 7단계 워크플로우

### Phase 1: 설계 학습 및 정리

사용자가 프로젝트를 언급하면 먼저 다음을 확인:

1. **메모리에 관련 컨텍스트가 있는가?** (이전 설계, 검증된 레시피, 도메인 지식)
2. **첨부 파일이 있는가?** (있으면 우선 읽고 학습)
3. **어떤 stack인가?** (`python` / `typescript` / `both`)
4. **MVP 범위가 명확한가?** (불명확하면 ask_user_input_v0로 좁힘)

설계 정리 시 반드시 포함할 항목:
- 프로젝트 정의 (한 줄)
- 도메인 모델 (DDD 분류)
- 헥사고날 레이어 구조
- Phase 0 harness 5게이트 매핑
- Phase 1 (MVP) 범위 — **반드시 1시간 안에 통과 가능한 크기**
- Phase 2+ (나중에 할 것) — 명시적으로 분리해서 scope creep 방지

### Phase 2: CLAUDE.md 작성

userPreferences 3번에 따라 코드 생성 전에 CLAUDE.md를 먼저 작성한다. 위치: 프로젝트 루트.

CLAUDE.md 필수 섹션:
1. 프로젝트 개요 (1문단)
2. 사용자 철학 (완벽보다 속도 / 의존보다 독립 / 작음보다 큰 스케일)
3. 강제 게이트 목록 (ruff, mypy --strict, import-linter, pytest, pip-audit, gitleaks)
4. main vs PR 정책 (main 엄격, PR 경고)
5. 도메인 레이어 규칙 (framework import 금지 등)
6. 게이트 실패 시 대응 절차
7. Phase별 범위 (현재 어디까지 / 다음에 무엇)

### Phase 3: 사용자 확인 (필수 게이트)

userPreferences 2번 — 코드 생성 전 반드시 사용자에게 진행 여부를 물어본다.

```
이 설계로 코드 생성을 시작할까요?

진행하면:
1. 컨테이너에서 코드 골격 생성
2. zip으로 묶어서 다운로드
3. PowerShell에서 풀고 bootstrap.ps1 실행 → GitHub repo 자동 생성 + push
4. Actions에서 CI 결과 확인
```

답이 "진행" / "go" / "ok" / "예" 류면 Phase 4로. 수정 요청이면 Phase 1으로 되돌아간다.

### Phase 4: 코드 골격 생성

`/home/claude/<project-name>/` 디렉토리에 다음을 생성:

**공통**:
- `CLAUDE.md` (Phase 2에서 작성한 것)
- `README.md` (실행 방법, 게이트 통과 명령어)
- `.gitignore`

**Python 프로젝트의 경우**:
- `pyproject.toml` (ruff, mypy, pytest, import-linter 설정 통합)
- `.importlinter` (헥사고날 contracts 3개)
- `src/<snake_name>/{domain,application,infrastructure,api}/__init__.py`
- `src/<snake_name>/__init__.py`
- 도메인 핵심 클래스 1~2개 (실제 동작하는 것)
- `tests/test_smoke.py` (최소 1개 통과 테스트)
- `.github/workflows/` (ci-python.yml, ci-security.yml)

**TypeScript 프로젝트의 경우**:
- `package.json`
- `tsconfig.json`
- `eslint.config.js`
- `.prettierrc.json`
- `src/index.ts` (최소 동작 코드)
- `tests/smoke.test.ts`
- `.github/workflows/` (ci-typescript.yml, ci-security.yml)

핵심 원칙:
- 빈 골격 금지. **반드시 게이트가 통과하는 최소 코드** 포함 (mypy strict, pytest 0개 통과 등 회피)
- 첫 push 시 CI가 모두 초록이어야 함 — 빨간 X로 시작하지 않는다

자세한 템플릿은 `references/templates/` 참조.

### Phase 5: GitHub Push (PowerShell 자동화)

코드 생성 후 다음 명령어 블록을 사용자에게 안내:

```powershell
# 1. zip 다운로드 후 풀기
cd ~\claudeapp
Expand-Archive -Path ~\Downloads\<project-name>.zip -DestinationPath . -Force

# 2. 다운로드 보안 표시 제거 (Windows 필수)
Get-ChildItem -Path ~\claudeapp\<project-name> -Recurse | Unblock-File

# 3. 프로젝트 폴더로 이동 + GitHub repo 생성 + push
cd ~\claudeapp\<project-name>
git init -b main
git add .
git commit -m "Initial: <project-name> with Phase 0 harness"
gh repo create <project-name> --private --source=. --push
```

또는 ci-harness-template 안의 bootstrap.ps1을 사용 (사용자가 이미 설치한 경우):

```powershell
~\claudeapp\ci-harness-template\bootstrap.ps1 -ProjectName "<project-name>" -Stack "python"
```

⚠️ **PowerShell 안내 시 항상 `.\스크립트.ps1` 형식으로 — 현재 폴더 스크립트는 PATH에서 제외**.

### Phase 6: CI 결과 확인

push 후 1~2분 기다린 다음:

```powershell
gh run list --limit 5
gh run view --log-failed   # 실패 시
```

또는 브라우저에서:
```
https://github.com/choiyj3431-beracks/<project-name>/actions
```

**결과 분석 매트릭스**:

| 결과 | 의미 | 다음 행동 |
|---|---|---|
| 모두 🟢 | Phase 0 harness 통과 | Phase 7로 (실전 개발 시작 가능) |
| 일부 🔴 | 하네스가 잡음 (정상) | 로그 분석 후 수정 → 재push |
| 모두 🔴 | workflow yaml 자체 문제 | yaml 검증 + 의존성 확인 |
| 보안 🔴 | gitleaks 시크릿 발견 | 즉시 키 폐기 + git history 정리 |

### Phase 7: 다음 단계 안내

CI 통과 확인 후 사용자에게 안내:

```
CI 통과! 이제 실전 개발 시작 가능합니다.

Claude Code CLI로 이어가기:
  cd ~\claudeapp\<project-name>
  claude

CLI에서 CLAUDE.md를 자동으로 컨텍스트로 읽어 같은 설계 기반으로 진행됩니다.
```

## 자주 발생하는 함정

### Windows PowerShell 관련 (homepc / DESKTOP-1U9JF7Q 공통)

| 증상 | 원인 | 해결 |
|---|---|---|
| `bootstrap.ps1: 인식되지 않습니다` | 현재 폴더가 PATH 제외 | `.\bootstrap.ps1` 사용 |
| `파일이 디지털 서명되지 않았습니다` | RemoteSigned 정책 + 인터넷 다운로드 마크 | `Get-ChildItem ... \| Unblock-File` |
| `파일을 로드할 수 없습니다` | ExecutionPolicy 없음 | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned -Force` |
| `Add-Content $PROFILE` 경로 없음 | PROFILE 폴더 미생성 | `New-Item -Path $PROFILE -ItemType File -Force` 먼저 |
| 한글 깨짐 (`???`) | 콘솔 인코딩 cp949 | `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8` |

### Import Linter 함정 (메모리 검증 사항)

- `root_package` (단수). `root_packages` 아님
- `include_external_packages = True` 필수
- contracts 3개: layered + forbidden + independence

### CI Yaml 함정

- `if: hashFiles('pyproject.toml') != ''` — Python/TS 둘 다 있는 repo에서 잘못된 jobs 실행 방지
- `continue-on-error: ${{ github.event_name == 'pull_request' }}` — main 엄격, PR 경고 정책 구현
- gitleaks는 `fetch-depth: 0` 필요 (full history)

### 일반 함정

- 첫 push에서 빨간 X 나오면 사용자 좌절감 큼 → **반드시 통과하는 최소 코드 포함**
- 의존성 설치 실패 시 fallback 명시 (`pip install -e ".[dev]" || pip install ruff mypy ...`)
- branch protection은 push 후 별도 설정 (자동화 가능하지만 첫 push 막힐 수 있어 주의)

## 사용자 환경 메모

이 스킬은 다음 환경을 가정 (메모리 기반):

| 항목 | 값 |
|---|---|
| GitHub 계정 | choiyj3431-beracks |
| 메인 개발 PC | DESKTOP-1U9JF7Q (Windows 11, Ryzen 5 5600, RTX 4060) |
| 보조 개발 PC (homepc) | GTX 1660 Ti PC (Windows 11, gh/git/python/node 모두 설치) |
| 프로젝트 루트 | `~\claudeapp\` |
| harness 템플릿 | `~\claudeapp\ci-harness-template\` |
| Python | 3.13 |
| Node | v24 |
| 별도 PC | SD Forge / Blog2Video 전용 (혼동 주의) |

## 참고 파일

- `references/templates/python-project.md` — Python 프로젝트 골격 상세
- `references/templates/typescript-project.md` — TS 프로젝트 골격 상세
- `references/claude-md-template.md` — CLAUDE.md 표준 양식
- `references/troubleshooting.md` — Windows/CI 함정 대처법 모음
- `assets/bootstrap.ps1` — Windows 자동화 스크립트 (재사용)
