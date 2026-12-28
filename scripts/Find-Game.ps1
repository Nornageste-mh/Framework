#Requires -Version 7.0
<#
.SYNOPSIS
    只读查询 Steam 多库、Epic 和 GOG 游戏，输出 JSON。
.DESCRIPTION
    不启动游戏，不修改商店、目录权限或配置。未收录的商店可由用户提供路径。
    标准输出为数组；中文诊断写入标准错误。退出码 0 有匹配，1 无匹配。
    经授权改编自 Game Access Kit 0.1.0，Pyrhame / Access Guild。
.PARAMETER SteamPaths
    可指定 Steam 根目录或库目录；用于便携安装及模拟目录检查。
.PARAMETER NoRegistry
    跳过注册表查询；可用于隔离的离线检查。
#>
param(
    [string]$Name = '',
    [string[]]$SteamPaths = @(),
    [string]$EpicManifestPath = [IO.Path]::Combine($env:ProgramData, 'Epic', 'EpicGamesLauncher', 'Data', 'Manifests'),
    [switch]$NoRegistry
)
$ErrorActionPreference = 'Stop'
$games = [Collections.Generic.List[object]]::new()
function Add-Game($store, $title, $id, $build, $path) {
    $games.Add([pscustomobject]@{
        store=$store; name=$title; id=$id; build=$build; path=$path
        pathExists=([bool]$path -and (Test-Path -LiteralPath $path -PathType Container))
    })
}
function Get-VdfValue([string]$content, [string]$key) {
    $match = [regex]::Match($content, '"' + [regex]::Escape($key) + '"\s+"([^"]*)"')
    if ($match.Success) { return $match.Groups[1].Value.Replace('\\','\') }
    return $null
}
$libraries = [Collections.Generic.List[string]]::new()
foreach ($library in $SteamPaths) { $libraries.Add($library) }
if (-not $NoRegistry) {
    try {
        $steam = (Get-ItemProperty -LiteralPath 'HKCU:\Software\Valve\Steam' -Name SteamPath).SteamPath
        if ($steam) { $libraries.Add($steam) }
    } catch { [Console]::Error.WriteLine('Steam 注册表未找到或不可读。') }
}
# Expand each original root once. Keep unavailable library records out of reads.
foreach ($library in @($libraries.ToArray())) {
    $vdf = [IO.Path]::Combine($library, 'steamapps', 'libraryfolders.vdf')
    if (Test-Path -LiteralPath $vdf -PathType Leaf) {
        try {
            foreach ($match in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw -Encoding UTF8), '"path"\s+"([^"]+)"')) {
                $libraries.Add($match.Groups[1].Value.Replace('\\','\'))
            }
        } catch { [Console]::Error.WriteLine("Steam 库清单不可读：$vdf") }
    }
}
$seen = @{}
foreach ($library in $libraries) {
    try { $full = [IO.Path]::GetFullPath($library).TrimEnd('\','/') }
    catch { [Console]::Error.WriteLine("Steam 库路径无效：$library"); continue }
    if ($seen.ContainsKey($full)) { continue }
    $seen[$full] = $true
    $apps = [IO.Path]::Combine($full,'steamapps')
    if (-not (Test-Path -LiteralPath $apps -PathType Container)) {
        [Console]::Error.WriteLine("Steam 库不可访问：$full"); continue
    }
    foreach ($acf in Get-ChildItem -LiteralPath $apps -File -Filter 'appmanifest_*.acf') {
        try {
            $content = Get-Content -LiteralPath $acf.FullName -Raw -Encoding UTF8
            $id = Get-VdfValue $content 'appid'
            if ($id -eq '228980') { continue }
            $dir = Get-VdfValue $content 'installdir'
            if (-not $id -or -not $dir) { throw '缺少标识或安装目录' }
            $common = [IO.Path]::Combine($apps,'common') + [IO.Path]::DirectorySeparatorChar
            $path = [IO.Path]::GetFullPath([IO.Path]::Combine($common,$dir))
            if (-not $path.StartsWith($common,[StringComparison]::OrdinalIgnoreCase)) { throw '安装路径超出 common 目录' }
            Add-Game 'steam' (Get-VdfValue $content 'name') $id (Get-VdfValue $content 'buildid') $path
        } catch { [Console]::Error.WriteLine("跳过无效 Steam 清单：$($acf.Name)，$($_.Exception.Message)") }
    }
}
if (Test-Path -LiteralPath $EpicManifestPath -PathType Container) {
    foreach ($item in Get-ChildItem -LiteralPath $EpicManifestPath -File -Filter '*.item') {
        try {
            $data = Get-Content -LiteralPath $item.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
            if (-not $data.InstallLocation) { throw '缺少安装位置' }
            Add-Game 'epic' $data.DisplayName $data.AppName $data.AppVersionString $data.InstallLocation
        } catch { [Console]::Error.WriteLine("跳过无效 Epic 清单：$($item.Name)，$($_.Exception.Message)") }
    }
}
if (-not $NoRegistry) {
    foreach ($root in @('HKLM:\SOFTWARE\WOW6432Node\GOG.com\Games','HKLM:\SOFTWARE\GOG.com\Games')) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        foreach ($key in Get-ChildItem -LiteralPath $root) {
            try {
                $data = Get-ItemProperty -LiteralPath $key.PSPath
                Add-Game 'gog' $data.gameName $data.gameID $data.ver $data.path
            } catch { [Console]::Error.WriteLine("跳过不可读 GOG 登记：$($key.PSChildName)") }
        }
    }
}
$result = @($games | Where-Object {
    -not $Name -or ($_.name -and $_.name.Contains($Name,[StringComparison]::OrdinalIgnoreCase)) -or
    ($_.path -and [IO.Path]::GetFileName($_.path).Contains($Name,[StringComparison]::OrdinalIgnoreCase))
} | Sort-Object store,id,path -Unique)
ConvertTo-Json -InputObject $result -Depth 4
if ($result.Count -eq 0) { [Console]::Error.WriteLine('没有匹配。可尝试英文名、短名称或用户提供的安装路径。'); exit 1 }
exit 0

