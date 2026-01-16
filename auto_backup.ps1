param(
  [string]$RepoPath = (Split-Path -Parent $MyInvocation.MyCommand.Path),
  [string]$Branch = "",
  [string]$CommitMessage = ""
)

Set-Location $RepoPath

if (-not (Test-Path ".git")) {
  git init | Out-Null
}

$gitUser = git config user.name
$gitEmail = git config user.email
if ([string]::IsNullOrWhiteSpace($gitUser) -or [string]::IsNullOrWhiteSpace($gitEmail)) {
  Write-Host "Git user.name/user.email 설정이 필요합니다."
  Write-Host "예: git config --global user.name \"Your Name\""
  Write-Host "    git config --global user.email \"you@example.com\""
  exit 1
}

$changes = git status --porcelain
if ([string]::IsNullOrWhiteSpace($changes)) {
  Write-Host "변경 사항이 없습니다."
  exit 0
}

git add -A
if ([string]::IsNullOrWhiteSpace($CommitMessage)) {
  $CommitMessage = "auto backup $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
}
git commit -m $CommitMessage | Out-Null

if ([string]::IsNullOrWhiteSpace($Branch)) {
  $currentBranch = git rev-parse --abbrev-ref HEAD 2>$null
  if ([string]::IsNullOrWhiteSpace($currentBranch) -or $currentBranch -eq "HEAD") {
    $Branch = "main"
  } else {
    $Branch = $currentBranch
  }
}

$remoteUrl = git remote get-url origin 2>$null
if (-not [string]::IsNullOrWhiteSpace($remoteUrl)) {
  git push -u origin $Branch
} else {
  Write-Host "origin remote이 없어 로컬 커밋만 생성했습니다."
}

