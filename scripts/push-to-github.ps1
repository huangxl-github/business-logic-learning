# 在能访问 GitHub 的网络环境下运行此脚本
# 用法：在 PowerShell 中执行 .\scripts\push-to-github.ps1

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot\..

# 刷新 PATH（确保 gh 可用）
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

$githubUser = "huangxl-github"
$repoName = "business-logic-learning"
$fullName = "$githubUser/$repoName"
$description = "6个月商业逻辑闭环学习计划：价值创造→价值传递→价值变现→反馈迭代"

Write-Host "=== 1. 检查 GitHub 登录状态 ===" -ForegroundColor Cyan
$authOk = $false
try {
    $env:GITHUB_TOKEN = $null
    gh auth status 2>$null
    if ($LASTEXITCODE -eq 0) { $authOk = $true }
} catch {}

if (-not $authOk) {
    Write-Host "尚未登录 GitHub，请在浏览器中完成授权..." -ForegroundColor Yellow
    gh auth login --hostname github.com --git-protocol https --web
}

Write-Host "`n=== 2. 创建远程仓库并推送 ===" -ForegroundColor Cyan

gh repo view $fullName 2>$null
if ($LASTEXITCODE -ne 0) {
    gh repo create $fullName `
        --public `
        --source=. `
        --remote=origin `
        --description $description `
        --push
} else {
    Write-Host "仓库已存在，直接推送..." -ForegroundColor Yellow
    git remote remove origin 2>$null
    git remote add origin "https://github.com/$fullName.git"
    git push -u origin main
}

Write-Host "`n=== 完成 ===" -ForegroundColor Green
Write-Host "仓库地址: https://github.com/$fullName"
gh repo view --web
