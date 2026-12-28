#Requires -Version 7.0
<#
.SYNOPSIS
    获取固定 Prism x64 版本到项目的独立新目录；DryRun 只输出计划。
.DESCRIPTION
    经授权改编自 Game Access Kit 0.1.0，Pyrhame / Access Guild。
    保留原件许可与 NOTICE，不部署游戏。已有目标目录拒绝覆盖。
    固定版本、URL 和 hash 一起核实更新。tolk-shim 不是通用迁移保证。
    退出码 0 成功，2 路径/覆盖问题，3 下载失败，4 指纹不符，5 包不完整。
#>
param(
    [Parameter(Mandatory)][string]$Destination,
    [string]$ProjectRoot = (Get-Location).Path,
    [ValidateSet('prism','tolk-shim')][string]$Variant = 'prism',
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$version = 'v0.18.2'
$url = 'https://github.com/ethindp/prism/releases/download/v0.18.2/prism-windows-x64.zip'
$expectedHash = '31c02e3ef2260b4d3b11fb00132f8eb12bc147b5fb17031b580670b117ba7d23'
function Fail([int]$code,[string]$message) { [Console]::Error.WriteLine($message); exit $code }
$entries = if ($Variant -eq 'prism') { @(
    @{from='dynamic/release/bin/prism.dll';to='prism.dll'},
    @{from='include/prism.h';to='include/prism.h'},
    @{from='include/prism_version.h';to='include/prism_version.h'}
) } else { @(@{from='static/release/bin/tolk.dll';to='tolk.dll'}) }
$entries += @(
    @{from='LICENSES/prism/mpl-2.0.txt';to='third-party/prism/mpl-2.0.txt'},
    @{from='NOTICE';to='third-party/prism/NOTICE'}
)
try {
    $root = [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath($ProjectRoot))
    $dest = [IO.Path]::GetFullPath($Destination)
    $prefix = $root + [IO.Path]::DirectorySeparatorChar
    if (-not $dest.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)) { throw '目标须为项目下的独立目录' }
    $probe = $dest
    while ($probe) {
        if ((Test-Path -LiteralPath $probe) -and
            ((Get-Item -LiteralPath $probe -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "拒绝重解析路径：$probe"
        }
        $probe = [IO.Path]::GetDirectoryName($probe)
    }
    if (Test-Path -LiteralPath $dest) { throw '目标已存在；请使用独立新目录，不覆盖共享库' }
} catch { Fail 2 "路径检查失败：$($_.Exception.Message)" }
$report = [pscustomobject]@{
    dryRun=[bool]$DryRun; version=$version; variant=$Variant; url=$url
    sha256=$expectedHash; destination=$dest; architecture='x64'
    files=@($entries | ForEach-Object { [IO.Path]::Combine($dest,$_.to) })
    note='此包为固定版本；兼容层与实际读屏能力另行验证。'
}
if ($DryRun) { $report | ConvertTo-Json -Depth 5; exit 0 }
$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$zip = [IO.Path]::Combine($tempRoot,('game-access-prism-' + [guid]::NewGuid().ToString('N') + '.zip'))
$stage = $dest + '.staging-' + [guid]::NewGuid().ToString('N')
$code = 3
try {
    Invoke-WebRequest -Uri $url -OutFile $zip
    $code = 4
    $actual = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
    if ($actual -ne $expectedHash) { throw "下载指纹不符，实际为 $actual" }
    $code = 5
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        foreach ($entry in $entries) {
            if (-not $archive.GetEntry($entry.from)) { throw "包缺少必要条目：$($entry.from)" }
        }
        [IO.Directory]::CreateDirectory($stage) | Out-Null
        foreach ($entry in $entries) {
            $target = [IO.Path]::Combine($stage,$entry.to)
            [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($archive.GetEntry($entry.from),$target,$false)
        }
    } finally { $archive.Dispose() }
    # Destination remains absent until every required entry has been extracted.
    [IO.Directory]::Move($stage,$dest)
} catch {
    [Console]::Error.WriteLine("Prism 获取失败：$($_.Exception.Message)")
    exit $code
} finally {
    if ([IO.Path]::GetFullPath($zip).StartsWith($tempRoot,[StringComparison]::OrdinalIgnoreCase)) {
        Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
    }
    # Only remove the unique staging sibling whose absolute path was checked.
    if (Test-Path -LiteralPath $stage) {
        $stageFull = [IO.Path]::GetFullPath($stage)
        if ($stageFull.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase) -and
            $stageFull -eq $stage -and
            -not ((Get-Item -LiteralPath $stageFull -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            Remove-Item -LiteralPath $stageFull -Recurse -Force
        }
    }
}
$report | ConvertTo-Json -Depth 5
exit 0
