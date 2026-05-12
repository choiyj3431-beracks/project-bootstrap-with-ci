# Troubleshooting

이번 세션에서 실제로 발생한 모든 함정 + 메모리에 누적된 함정 정리.

## Windows PowerShell 함정

### 1. `bootstrap.ps1: 인식되지 않습니다`

**원인**: PowerShell은 보안상 현재 폴더를 PATH에서 제외함. 의도된 동작.

**해결**: 항상 `.\` 접두사 사용.
```powershell
.\bootstrap.ps1 -ProjectName "..."
```

### 2. `파일이 디지털 서명되지 않았습니다`

**원인**: ExecutionPolicy가 Restricted 또는 AllSigned.

**해결** (한 번만):
```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
```

### 3. `파일을 로드할 수 없습니다` (정책 풀었는데도)

**원인**: 인터넷에서 다운로드한 zip의 보안 마크(Zone.Identifier)가 모든 파일에 상속됨.

**해결**:
```powershell
Get-ChildItem -Path <폴더경로> -Recurse | Unblock-File
```

### 4. `Set-ExecutionPolicy` 실행 후 아무 출력 없음

**진단**: 정상. PowerShell의 `Set-` 계열은 성공 시 silent. 빨간 글씨 안 뜨면 OK.

**확인**:
```powershell
Get-ExecutionPolicy -List
```

### 5. `Add-Content $PROFILE` 경로 없음

**원인**: PROFILE 폴더 미생성. PowerShell 처음 쓰는 사용자는 흔함.

**해결**:
```powershell
New-Item -Path $PROFILE -ItemType File -Force
# 그 다음 Add-Content
```

### 6. 콘솔 한글 깨짐 (`???`)

**원인**: cp949 인코딩.

**해결** (PROFILE에 추가):
```powershell
Add-Content $PROFILE "`n[Console]::OutputEncoding = [System.Text.Encoding]::UTF8"
. $PROFILE   # 즉시 적용
```

OneDrive 동기화 사용 시: PROFILE이 OneDrive에 저장되면 다른 PC에도 자동 적용.

### 7. `git push` LF→CRLF 경고

**진단**: 정상 (Windows 기본 동작). push는 성공함.

**완전 무시 가능**. 신경쓰이면:
```powershell
git config --global core.autocrlf input
```

## GitHub CLI 함정

### 8. `gh auth login` 프로토콜 선택

**답**: HTTPS (SSH 아님).

이유: gh가 토큰 자동 관리, 회사망에서 22 포트 막혀도 동작.

### 9. `gh repo create` 시 organization 선택

**원인**: 사용자가 여러 GitHub org에 속해 있으면 선택 화면 뜸.

**해결**: 본인 계정 선택. 본 사용자는 `choiyj3431-beracks`.

### 10. `failed to get run log: log not found`

**원인**: GitHub Actions 로그가 만료됐거나 네트워크 일시 오류.

**해결**:
```powershell
gh run list --limit 5    # 다시 시도
# 또는 브라우저에서 직접 확인
```

## CI Yaml 함정

### 11. ci-python.yml과 ci-typescript.yml이 잘못된 프로젝트에서 실행

**해결**: 각 yaml에 `if: hashFiles('pyproject.toml') != ''` 또는 `if: hashFiles('package.json') != ''` 조건 추가.

### 12. main 엄격, PR 경고 정책 구현

```yaml
- run: ruff check .
  continue-on-error: ${{ github.event_name == 'pull_request' }}
```

main에서는 실패하면 빨간 X, PR에서는 노란 경고만.

### 13. gitleaks가 history 못 봄

**원인**: actions/checkout 기본은 shallow clone (depth=1).

**해결**:
```yaml
- uses: actions/checkout@v4
  with:
    fetch-depth: 0
```

## Import Linter 함정 (메모리 검증 사항)

### 14. `root_package` vs `root_packages`

**올바름**: `root_package` (단수).

복수형은 다른 의미. 단수 사용.

### 15. `include_external_packages` 누락

```ini
[importlinter]
root_package = my_project
include_external_packages = True   # 필수
```

이게 없으면 `forbidden_modules`로 fastapi 같은 외부 패키지 검사가 동작 안 함.

## 일반 함정

### 16. 빈 골격으로 첫 push 시 빨간 X

**원인**: pytest "no tests collected", mypy "no files to check" 등.

**해결**: 첫 push 전에 **반드시 통과하는 최소 코드** 포함. `references/templates/python-project.md` 참조.

### 17. `pip install -e ".[dev]"` 실패

**원인**: pyproject.toml의 의존성 정의 문제 또는 네트워크.

**해결**: CI yaml에 fallback:
```yaml
- run: pip install -e ".[dev]" || pip install ruff mypy import-linter pytest pytest-cov pip-audit
```

### 18. mypy --strict가 너무 엄격해서 통과 못 함

**원인**: 라이브러리에 type stub 없음.

**해결**:
```toml
[[tool.mypy.overrides]]
module = ["문제_라이브러리.*"]
ignore_missing_imports = true
```

### 19. 시크릿이 commit에 들어감 (HIRA 사건 재발 방지)

**예방**: gitleaks가 push 전에 자동 차단.

**사후 대응** (이미 commit된 경우):
1. 즉시 해당 키 폐기 (HIRA, Anthropic, OpenAI 어디든)
2. `git filter-repo --invert-paths --path <파일>` 또는 BFG로 history 정리
3. force push로 GitHub 덮어쓰기
4. .env에 다시 작성하고 .gitignore 확인

## 진단 체크리스트

문제 발생 시 순서대로 확인:

1. **PowerShell 출력에 빨간 글씨 있는가?** → 그 메시지 그대로 검색
2. **`Get-ExecutionPolicy -List`**: CurrentUser가 RemoteSigned인가?
3. **`gh auth status`**: Logged in 떴는가?
4. **`git status`**: working tree clean인가?
5. **`gh run list --limit 3`**: 최근 CI 결과 확인
6. **브라우저에서 Actions 페이지 직접 확인** — 가장 빠름
