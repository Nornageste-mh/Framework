#Requires -Version 7.0
<#
.SYNOPSIS
    只读检查所声明加载器、可选语音文件和项目 XML，不验证游戏内行为。
.DESCRIPTION
    不安装、不复制、不要求反编译目录。文件存在不等于兼容或实际发声。
    退出码 0 未发现静态错误，1 发现错误；警告与未知在报告中保留。
#>
param(
    [Parameter(Mandatory)][string]$GamePath,
    [string]$ProjectPath=(Get-Location).Path,
    [Parameter(Mandatory)][ValidateSet('melonloader','bepinex-mono','bepinex-il2cpp','ue4ss','custom')][string]$Loader,
    [ValidateSet('x86','x64','arm64','unknown')][string]$Architecture='unknown',
    [ValidateSet('none','tolk','prism','external','native')][string]$SpeechBackend='none',
    [string]$SpeechDirectory,
    [string]$ProjectFile
)
$ErrorActionPreference='Stop'
$checks=[Collections.Generic.List[object]]::new()
function Check([string]$name,[string]$status,[string]$detail) {
    $checks.Add([pscustomobject]@{ name=$name; status=$status; detail=$detail })
}
foreach ($entry in @(@('游戏目录',$GamePath),@('项目目录',$ProjectPath))) {
    Check $entry[0] $(if(Test-Path -LiteralPath $entry[1] -PathType Container){'通过'}else{'错误'}) $entry[1]
}
if (@($checks | Where-Object status -eq '错误').Count) { $checks | ConvertTo-Json -Depth 5; exit 1 }
$loaderFiles = switch($Loader) {
    'melonloader' { @('MelonLoader/net6/MelonLoader.dll','MelonLoader/net35/MelonLoader.dll') }
    'bepinex-mono' { @('BepInEx/core/BepInEx.dll') }
    'bepinex-il2cpp' { @('BepInEx/core/BepInEx.Unity.IL2CPP.dll') }
    'ue4ss' { @('UE4SS.dll','ue4ss/UE4SS.dll') }
    default { @() }
}
if ($loaderFiles.Count) {
    $present=@($loaderFiles | Where-Object { Test-Path -LiteralPath ([IO.Path]::Combine($GamePath,$_)) -PathType Leaf })
    Check '所声明加载器文件' $(if($present.Count){'通过'}else{'错误'}) ($loaderFiles -join ' 或 ')
} else { Check '自定义入口' '未知' '根据当前项目接口另核实，不套用 Unity 门槛。' }
function Machine([string]$file) {
    $stream=[IO.File]::OpenRead($file); $reader=[IO.BinaryReader]::new($stream)
    try {
        if ($reader.ReadUInt16() -ne 0x5a4d) { return 'unknown' }
        $stream.Position=0x3c; $offset=$reader.ReadUInt32()
        if ($offset+6 -gt $stream.Length) { return 'unknown' }
        $stream.Position=$offset
        if ($reader.ReadUInt32() -ne 0x4550) { return 'unknown' }
        switch($reader.ReadUInt16()) { 0x14c {'x86'} 0x8664 {'x64'} 0xaa64 {'arm64'} default {'unknown'} }
    } finally { $reader.Dispose(); $stream.Dispose() }
}
if (-not $SpeechDirectory) { $SpeechDirectory=$GamePath }
if ($SpeechBackend -in 'tolk','prism') {
    $native=[IO.Path]::Combine($SpeechDirectory, $(if($SpeechBackend -eq 'tolk'){'Tolk.dll'}else{'prism.dll'}))
    if (-not (Test-Path -LiteralPath $native -PathType Leaf)) { Check '语音库' '错误' $native }
    else {
        try { $actual=Machine $native } catch { $actual='unknown' }
        $status=if($actual -eq 'unknown' -or $Architecture -eq 'unknown'){'未知'}elseif($actual -eq $Architecture){'通过'}else{'错误'}
        Check '语音库 PE 架构' $status ("实际 $actual，声明 $Architecture；不证明后端或依赖已加载。")
    }
    Check '语音依赖和实际输出' '未知' '按选定发行包清单核实依赖、许可、线程和玩家读屏结果；不假定所有包相同。'
}
if (-not $ProjectFile) {
    $projects=@(Get-ChildItem -LiteralPath $ProjectPath -File -Filter '*.csproj')
    if ($projects.Count -eq 1) { $ProjectFile=$projects[0].FullName }
    elseif ($projects.Count -gt 1) { Check '选择项目' '错误' '多个 csproj，请显式指定 ProjectFile。' }
}
if ($ProjectFile) {
    try {
        [xml]$xml=Get-Content -LiteralPath $ProjectFile -Raw -Encoding UTF8
        $framework=$xml.SelectSingleNode('//TargetFramework')
        Check '项目 XML' '通过' $ProjectFile
        if (-not $framework -or $framework.InnerText -match 'TARGET_FRAMEWORK') { Check '目标框架' '错误' '缺少或尚未填写。' }
        foreach ($hint in $xml.SelectNodes('//HintPath')) {
            if ($hint.InnerText -match 'GAME_DIRECTORY|SPIELORDNER|RUNTIME_DIRECTORY|GAME_DATA_DIRECTORY') { Check '引用路径' '错误' $hint.InnerText }
            elseif ($hint.InnerText.Contains('$(')) { Check '引用路径' '未知' '含 MSBuild 属性，需实际构建解析。' }
            else {
                $reference=[IO.Path]::GetFullPath([IO.Path]::Combine([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($ProjectFile)),$hint.InnerText))
                Check '引用文件' $(if(Test-Path -LiteralPath $reference -PathType Leaf){'通过'}else{'错误'}) $reference
            }
        }
        if ($xml.SelectNodes('//Target[contains(@AfterTargets,"Build")]/Copy').Count) { Check '构建自动复制' '错误' '移除构建后复制，使用独立部署清单。' }
        $removes=($xml.SelectNodes('//Compile[@Remove]') | ForEach-Object { $_.Remove }) -join ';'
        if ($removes -notmatch 'decompiled' -or $removes -notmatch 'reverse') { Check '逆向目录编译排除' '警告' '按项目设置排除 reverse 与 decompiled；不要求创建这些目录。' }
    } catch { Check '项目 XML 读取' '错误' $_.Exception.Message }
} else { Check '项目文件' '未知' '非 .NET 项目可不适用；本脚本不判断代码可构建。' }
[pscustomobject]@{
    scope='仅文件和 XML 静态检查'; checks=$checks.ToArray()
    errors=@($checks | Where-Object status -eq '错误').Count
    note='未验证加载器兼容、注入、语音、输入或玩家任务。'
} | ConvertTo-Json -Depth 6
if (@($checks | Where-Object status -eq '错误').Count) { exit 1 }
exit 0
