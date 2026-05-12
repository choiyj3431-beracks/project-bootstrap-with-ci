# bootstrap.ps1
# 사용법: .\bootstrap.ps1 -ProjectName "my-project" -Stack "python" [-Private]
# Stack: python | typescript | both

param(
    [Parameter(Mandatory=$true)][string]$ProjectName,
    [Parameter(Mandatory=$true)][ValidateSet("python","typescript","both")][string]$Stack,
    [switch]$Private = $true,
    [string]$BasePath = "$env:USERPROFILE\claudeapp"
)

$ErrorActionPreference = "Stop"

# 1. 프로젝트 디렉토리 생성
$projectPath = Join-Path $BasePath $ProjectName
if (Test-Path $projectPath) {
    Write-Error "이미 존재: $projectPath"
    exit 1
}
New-Item -ItemType Directory -Path $projectPath -Force | Out-Null
Set-Location $projectPath
Write-Host "✓ 프로젝트 디렉토리 생성: $projectPath" -ForegroundColor Green

# 2. CI harness 템플릿 복사
$templateSource = "$env:USERPROFILE\claudeapp\ci-harness-template"
if (-not (Test-Path $templateSource)) {
    Write-Error "템플릿 없음: $templateSource"
    Write-Host "먼저 템플릿을 ~/claudeapp/ci-harness-template/ 에 풀어두세요"
    exit 1
}
Copy-Item -Path "$templateSource\*" -Destination $projectPath -Recurse -Force
Copy-Item -Path "$templateSource\.github" -Destination $projectPath -Recurse -Force
Get-ChildItem $templateSource -Filter ".*" -File | ForEach-Object {
    Copy-Item $_.FullName -Destination $projectPath -Force
}
Write-Host "✓ CI harness 템플릿 복사" -ForegroundColor Green

# 3. 프로젝트 이름 치환
$dashName = $ProjectName
$snakeName = $ProjectName -replace '-','_'
(Get-Content "$projectPath\pyproject.toml") `
    -replace 'your-project-name', $dashName `
    -replace 'your_project_name', $snakeName `
    | Set-Content "$projectPath\pyproject.toml"
(Get-Content "$projectPath\.importlinter") `
    -replace 'your_project_name', $snakeName `
    | Set-Content "$projectPath\.importlinter"
(Get-Content "$projectPath\package.json") `
    -replace 'your-project-name', $dashName `
    | Set-Content "$projectPath\package.json"
Write-Host "✓ 프로젝트 이름 치환 ($dashName / $snakeName)" -ForegroundColor Green

# 4. Stack에 따라 불필요한 파일 제거
if ($Stack -eq "python") {
    Remove-Item "$projectPath\package.json","$projectPath\eslint.config.js","$projectPath\tsconfig.json","$projectPath\.prettierrc.json" -ErrorAction SilentlyContinue
    Remove-Item "$projectPath\.github\workflows\ci-typescript.yml" -ErrorAction SilentlyContinue
    Write-Host "✓ Python 전용 정리" -ForegroundColor Green
}
elseif ($Stack -eq "typescript") {
    Remove-Item "$projectPath\pyproject.toml","$projectPath\.importlinter" -ErrorAction SilentlyContinue
    Remove-Item "$projectPath\.github\workflows\ci-python.yml" -ErrorAction SilentlyContinue
    Write-Host "✓ TypeScript 전용 정리" -ForegroundColor Green
}

# 5. 기본 디렉토리 구조
if ($Stack -in @("python","both")) {
    New-Item -ItemType Directory -Path "$projectPath\src\$snakeName" -Force | Out-Null
    New-Item -ItemType Directory -Path "$projectPath\src\$snakeName\domain" -Force | Out-Null
    New-Item -ItemType Directory -Path "$projectPath\src\$snakeName\application" -Force | Out-Null
    New-Item -ItemType Directory -Path "$projectPath\src\$snakeName\infrastructure" -Force | Out-Null
    New-Item -ItemType Directory -Path "$projectPath\src\$snakeName\api" -Force | Out-Null
    New-Item -ItemType Directory -Path "$projectPath\tests" -Force | Out-Null
    "" | Set-Content "$projectPath\src\$snakeName\__init__.py"
}

# 6. Git init + commit
Set-Location $projectPath
git init -b main | Out-Null
git add . | Out-Null
git commit -m "Initial: CI harness from template" | Out-Null
Write-Host "✓ Git 초기화 + 첫 commit" -ForegroundColor Green

# 7. GitHub repo 생성
$visibility = if ($Private) { "--private" } else { "--public" }
gh repo create $dashName $visibility --source=. --push
Write-Host "✓ GitHub repo 생성 + push" -ForegroundColor Green

# 8. 결과 출력
Write-Host ""
Write-Host "==================== 완료 ====================" -ForegroundColor Cyan
Write-Host "프로젝트: $projectPath"
Write-Host "GitHub: https://github.com/$(gh api user -q .login)/$dashName"
Write-Host "Actions: https://github.com/$(gh api user -q .login)/$dashName/actions"
Write-Host ""
Write-Host "다음 단계:"
Write-Host "  cd $projectPath"
Write-Host "  claude   # Claude Code CLI 시작"
Write-Host "==============================================" -ForegroundColor Cyan
