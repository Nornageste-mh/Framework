#Requires -Version 7.0
<#
.SYNOPSIS
    从指定 MelonLoader 日志只读提取最后出现的关键值，输出 JSON。
.DESCRIPTION
    日志可能过期；这些值不是当前启动或目标框架兼容的独立证明。
#>
param([string]$LogPath,[string]$GamePath)
$ErrorActionPreference='Stop'
if (-not $LogPath) {
    $LogPath = if ($GamePath) { [IO.Path]::Combine($GamePath,'MelonLoader','Latest.log') } else { 'MelonLoader/Latest.log' }
}
if (-not (Test-Path -LiteralPath $LogPath -PathType Leaf)) {
    [Console]::Error.WriteLine("找不到日志：$LogPath。请先核对本次正常启动和真实目录。"); exit 1
}
$content=Get-Content -LiteralPath $LogPath -Raw -Encoding UTF8
function Last-Value([string]$pattern) {
    $found=[regex]::Matches($content,$pattern)
    if ($found.Count) { return $found[$found.Count-1].Groups[1].Value.Trim() }
    return $null
}
[pscustomobject]@{
    gameName=Last-Value '(?im)Game Name:\s*([^\r\n]+)'
    developer=Last-Value '(?im)Game Developer:\s*([^\r\n]+)'
    runtimeType=Last-Value '(?im)Runtime Type:\s*([^\r\n]+)'
    unityVersion=Last-Value '(?im)Game Engine:\s*Unity\s*v?([^\s]+)'
    loaderVersion=Last-Value 'MelonLoader\s+v([^\s]+)'
    logPath=[IO.Path]::GetFullPath($LogPath)
    modifiedUtc=(Get-Item -LiteralPath $LogPath).LastWriteTimeUtc.ToString('o')
    note='目标框架另核对当前加载器程序集；不能将旧日志或 net35 标签直接当作 CLR 版本。'
} | ConvertTo-Json
