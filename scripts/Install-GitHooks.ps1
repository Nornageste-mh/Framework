#Requires -Version 7.0
<#
.SYNOPSIS
    在当前仓库安装暂存内容检查；拒绝覆盖已有不同 hook。
.DESCRIPTION
    不改变其他仓库或全局配置，使用 Git 返回的 hooks 路径，适配 worktree。
#>
$ErrorActionPreference='Stop'
$hooksPath=git rev-parse --git-path hooks
if ($LASTEXITCODE -ne 0) { [Console]::Error.WriteLine('当前目录不是 Git 仓库。'); exit 1 }
$hooksOverride=git config --get core.hooksPath
if ($LASTEXITCODE -eq 0) { throw "已有 core.hooksPath 配置，可能为共享入口；保留原路径，手动合并：$hooksOverride" }
if ($LASTEXITCODE -ne 1) { throw '无法核对 hooks 路径配置，停止安装。' }
$hooksFull=[IO.Path]::GetFullPath($hooksPath)
foreach ($name in @('pre-commit','Test-StagedGameCode.ps1')) {
    $source=Join-Path $PSScriptRoot "hooks/$name"; $target=Join-Path $hooksFull $name
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "缺少源 hook：$source" }
    if ((Test-Path -LiteralPath $target) -and
        (Get-FileHash -LiteralPath $target).Hash -ne (Get-FileHash -LiteralPath $source).Hash) {
        throw "已有不同 hook，保留原件；请手动合并后再安装：$target"
    }
}
[IO.Directory]::CreateDirectory($hooksFull) | Out-Null
foreach ($name in @('pre-commit','Test-StagedGameCode.ps1')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "hooks/$name") -Destination (Join-Path $hooksFull $name)
}
Write-Output '暂存内容检查已安装。需要 PowerShell 7；检查 reverse/decompiled 路径与暂存的反编译标记。'
