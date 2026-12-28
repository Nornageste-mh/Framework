#Requires -Version 7.0
<#
.SYNOPSIS
    在临时目录检查整合模板；不联网、不启动游戏、不调用语音 DLL。
.DESCRIPTION
    原件目录可选，提供时核对 85 件来源指纹。宿主替身用于离线编译。
    退出码 0 通过、1 失败；结果不代表游戏内与读屏器实机验收。
#>
param([string]$OriginalSource)
$ErrorActionPreference='Stop'
# Child pwsh processes inherit the console output code page; force UTF-8 so JSON
# containing Chinese paths is decoded consistently when stdout is captured.
$originalOutputEncoding=[Console]::OutputEncoding
$restoreOutputEncoding=$false
try { [Console]::OutputEncoding=[Text.UTF8Encoding]::new($false); $restoreOutputEncoding=$true } catch { }
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$passed=[Collections.Generic.List[string]]::new()
$tempRoot=[IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$fixture=[IO.Path]::Combine($tempRoot,('access-template-check-'+[guid]::NewGuid().ToString('N')))
[IO.Directory]::CreateDirectory($fixture) | Out-Null
$junction=$null
$pwsh=(Get-Command pwsh -ErrorAction Stop).Source
function Require([bool]$Value,[string]$Message) { if(-not $Value){throw $Message} }
function Passed([string]$Message) { $passed.Add($Message); Write-Output "通过：$Message" }
function Text-File([string]$Path,[string]$Text) {
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path)) | Out-Null
    [IO.File]::WriteAllText($Path,$Text,[Text.UTF8Encoding]::new($false))
}
function Run-Process([string]$Program,[string[]]$Arguments,[string]$Directory=$fixture) {
    $start=[Diagnostics.ProcessStartInfo]::new($Program)
    $start.WorkingDirectory=$Directory; $start.UseShellExecute=$false
    $start.RedirectStandardOutput=$true; $start.RedirectStandardError=$true
    $start.StandardOutputEncoding=[Text.UTF8Encoding]::new($false)
    $start.StandardErrorEncoding=[Text.UTF8Encoding]::new($false)
    foreach($argument in $Arguments){$start.ArgumentList.Add($argument)}
    $process=[Diagnostics.Process]::Start($start)
    try {
        $stdout=$process.StandardOutput.ReadToEndAsync(); $stderr=$process.StandardError.ReadToEndAsync()
        if(-not $process.WaitForExit(30000)){ $process.Kill($true); throw '检查子进程超时，已停止。' }
        return [pscustomobject]@{code=$process.ExitCode;out=$stdout.Result;err=$stderr.Result}
    } finally { $process.Dispose() }
}
function Run-Script([string]$Path,[string[]]$Arguments=@(),[string]$Directory=$fixture) {
    return Run-Process $pwsh (@('-NoProfile','-File',$Path)+$Arguments) $Directory
}
function Good($Result,[string]$Label) { Require ($Result.code -eq 0) ("$Label 失败："+$Result.err+$Result.out) }
function Refused($Result,[string]$Label) { Require ($Result.code -ne 0) "$Label 未拒绝" }
function Json-Of($Result) { return ConvertFrom-Json -InputObject $Result.out }
function Hash([string]$Path) { return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }
function New-Pe([string]$Path,[int]$Machine=0x8664,[bool]$Managed=$false,[int]$Length=512) {
    $bytes=[byte[]]::new($Length)
    $bytes[0]=0x4d; $bytes[1]=0x5a
    [BitConverter]::GetBytes([uint32]0x80).CopyTo($bytes,0x3c)
    [BitConverter]::GetBytes([uint32]0x4550).CopyTo($bytes,0x80)
    [BitConverter]::GetBytes([uint16]$Machine).CopyTo($bytes,0x84)
    [BitConverter]::GetBytes([uint16]240).CopyTo($bytes,0x94)
    $magic=if($Machine -in 0x8664,0xaa64){0x20b}else{0x10b}
    [BitConverter]::GetBytes([uint16]$magic).CopyTo($bytes,0x98)
    if($Managed) {
        $clr=0x98+$(if($magic -eq 0x20b){112}else{96})+14*8
        [BitConverter]::GetBytes([uint32]1).CopyTo($bytes,$clr)
        [BitConverter]::GetBytes([uint32]72).CopyTo($bytes,$clr+4)
    }
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path)) | Out-Null
    [IO.File]::WriteAllBytes($Path,$bytes)
}
try {
    $gitExecutable=@(Get-Command git -CommandType Application -ErrorAction Stop)[0].Source
    $families=@('unity-mono','unity-il2cpp','unreal','godot','gamemaker','rpgmaker-web-vn','dotnet-custom','native-custom','script-extender-engines','emulation','scripted','other')
    $topics=@('recon','inject','speech','text','scanner','autowalk')
    foreach($family in $families){foreach($topic in $topics){
        $path=Join-Path $root "references/engines/$family/$topic.md"
        Require (Test-Path -LiteralPath $path -PathType Leaf) "参考缺失：$family/$topic"
        Require ((Get-Content -LiteralPath $path -Raw) -match '[\u4e00-\u9fff]') "参考非中文：$family/$topic"
    }}
    Require (@(Get-ChildItem (Join-Path $root 'references/engines') -File -Recurse -Filter '*.md').Count -eq 72) '参考应为 72 份。'
    $entryPath=Join-Path $root 'AGENTS.md'
    $claudePath=Join-Path $root 'CLAUDE.md'
    Require (Test-Path -LiteralPath $entryPath -PathType Leaf) 'DSH 主入口缺失：AGENTS.md'
    Require (Test-Path -LiteralPath $claudePath -PathType Leaf) 'DSH 兼容入口缺失：CLAUDE.md'
    $entryText=Get-Content -LiteralPath $entryPath -Raw -Encoding UTF8
    $claudeText=Get-Content -LiteralPath $claudePath -Raw -Encoding UTF8
    Require ($entryText.Trim() -eq $claudeText.Trim()) 'DSH 的 CLAUDE.md 应与 AGENTS.md 逐字一致以去重。'
    Require ($entryText.Contains('.dsh/skills') -and $entryText.Contains('`skill`')) 'DSH 主入口未说明 .dsh/skills 与 skill 工具。'
    $skills=@(Get-ChildItem -LiteralPath (Join-Path $root '.dsh/skills') -Directory | ForEach-Object FullName)
    Require ($skills.Count -eq 12) 'DSH 技能应为十二个。'
    foreach($name in @('start','game-recon','inject','speech','screen-text','scanner','autowalk','game-access-template','game-audio-description','game-control-hints','game-context-glossary','game-accessible-panels')){
        Require (Test-Path -LiteralPath (Join-Path $root ".dsh/skills/$name/SKILL.md") -PathType Leaf) "DSH 技能缺失：$name"
    }
    Require (-not (Test-Path -LiteralPath (Join-Path $root '.agents/skills'))) 'DSH 版不应保留旧的 .agents/skills 根，避免同名技能重复。'
    Require (-not (Test-Path -LiteralPath (Join-Path $root 'skills'))) 'DSH 版不应保留旧的 skills 根，技能统一位于 .dsh/skills。'
    $routerText=Get-Content -LiteralPath (Join-Path $root '.dsh/skills/game-access-template/SKILL.md') -Raw -Encoding UTF8
    Require ($routerText -match '(?m)^disable-model-invocation: true\r?$') '总路由应仅由用户显式调用，避免与阶段／专题技能重复加载。'
    foreach($skill in $skills){
        $text=Get-Content -LiteralPath (Join-Path $skill 'SKILL.md') -Raw
        Require ($text -match '(?s)^---\r?\nname: ([a-z0-9]+(?:-[a-z0-9]+)*)\r?\ndescription: ([^\r\n]+)\r?\n(?:[a-z][a-z0-9-]*: [^\r\n]+\r?\n)*---') "技能头部错误：$skill"
        $skillName=$Matches[1]; $skillDescription=$Matches[2]
        Require ($skillName.Length -le 64 -and $skillDescription.Length -le 1024 -and $skillDescription.Length -gt 0) "技能头部长度错误：$skill"
        Require ($skillDescription -notmatch '[<>]|^\[TODO:' -and $text -notmatch '(?m)^\s*\[TODO:[^\r\n]*\]\s*$') "技能残留占位说明：$skill"
        Require ($skillDescription -match '[\u4e00-\u9fff]') "技能说明非中文：$skill"
    }
    $prose=@(Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object Name -Match '\.md(\.template)?$')
    foreach($file in $prose) {
        $fenced=$false
        foreach($line in Get-Content -LiteralPath $file.FullName -Encoding UTF8) {
            if($line -match '^\s*(\x60{3,}|~{3,})'){$fenced=-not $fenced; continue}
            if($fenced){continue}
            Require (-not($line -notmatch '[\u4e00-\u9fff]' -and $line -match '^[#>*\s-]*[A-Za-z]+(?: [A-Za-z]+){7,}[.!:]$')) "发现待中文审校的正文：$($file.FullName)：$line"
        }
    }
    Passed ('DSH 主入口与 CLAUDE 同文、'+$skills.Count+'个 .dsh 技能（总路由仅用户显式调用）、72份参考及模板自身正文结构（不读取父级工程）')
    $links=0
    foreach($file in $prose) {
        $content=Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
        $content=[regex]::Replace($content,'(?ms)^\s*(\x60{3,}|~{3,}).*?^\s*\1[ \t]*$','')
        foreach($match in [regex]::Matches($content,'(?<!!)\[[^\]\r\n]+\]\(([^)\r\n]+)\)')) {
            $target=$match.Groups[1].Value.Trim()
            if($target -match '^[a-zA-Z][a-zA-Z0-9+.-]*:|^#'){continue}
            $target=($target -split '#',2)[0].Trim('<','>')
            if(-not $target){continue}
            $target=[Uri]::UnescapeDataString($target)
            $resolved=[IO.Path]::GetFullPath([IO.Path]::Combine($file.DirectoryName,$target))
            Require ($resolved.StartsWith($root+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)) "本地链接越出模板：$($file.FullName) → $target"
            Require (Test-Path -LiteralPath $resolved) "本地链接失效：$($file.FullName) → $target"
            $links++
        }
    }
    Passed "本地 Markdown 链接（$links 个）"
    $ledger=Get-Content -LiteralPath (Join-Path $root 'docs/integration/source-coverage.zh-CN.md') -Raw
    $sourceRows=[regex]::Matches($ledger,'原件 \x60([^\x60]+)\x60；SHA-256 \x60([A-F0-9]{64})\x60')
    Require ($sourceRows.Count -eq 85) '来源记录应为 85 件。'
    foreach($row in $sourceRows) {
        $relative=$row.Groups[1].Value
        $mapped=switch($relative) {
            'scripts/find-game.ps1' {'scripts/Find-Game.ps1'}
            'scripts/detect-engine.ps1' {'scripts/Detect-GameEngine.ps1'}
            'scripts/get-prism.ps1' {'scripts/Get-Prism.ps1'}
            default {
                if($relative -match '^skills/(.+)$') { ".dsh/skills/$($Matches[1])" }
                elseif($relative -match '^\.agents/skills/(.+)$') { ".dsh/skills/$($Matches[1])" }
                else { $relative }
            }
        }
        Require (Test-Path -LiteralPath (Join-Path $root $mapped) -PathType Leaf) "来源对应内容缺失：$relative → $mapped"
    }
    if($OriginalSource) {
        foreach($row in $sourceRows){
            $relative=$row.Groups[1].Value; $source=Join-Path $OriginalSource $relative
            Require ((Hash $source) -eq $row.Groups[2].Value) "原件指纹改变：$relative"
            if($relative -match '^references/engines/'){
                $original=Get-Content -LiteralPath $source -Raw
                if($original -match 'UNTESTED|UNVERIFIED|HYPOTHESIS'){
                    Require ((Get-Content -LiteralPath (Join-Path $root $relative) -Raw) -match '未测试|未(?:实机)?验证|待验证|假设|未知') "未验证状态未保留：$relative"
                }
            }
        }
        $marked=0; $occurrences=0
        foreach($file in Get-ChildItem -LiteralPath (Join-Path $OriginalSource 'references/engines') -File -Recurse -Filter '*.md'){
            $n=[regex]::Matches((Get-Content -LiteralPath $file.FullName -Raw),'UNTESTED|UNVERIFIED|HYPOTHESIS','IgnoreCase').Count
            if($n){$marked++;$occurrences+=$n}
        }
        Require ($marked -eq 36 -and $occurrences -eq 55) '原参考验证标记统计改变。'
        Passed '85 件原件指纹及 36 份／55 处验证状态'
    } else { Passed '85 件来源记录结构（未提供原件目录，不核对外部文件）' }
    foreach($file in Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object Name -Match '\.ps1(\.template)?$'){
        $errors=$null; $tokens=$null
        [Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$errors) | Out-Null
        Require ($errors.Count -eq 0) "PowerShell 语法错误：$($file.FullName)：$errors"
    }
    foreach($file in Get-ChildItem -LiteralPath (Join-Path $root 'templates') -Recurse -File -Filter '*.csproj.template'){
        [xml]$xml=Get-Content -LiteralPath $file.FullName -Raw
        Require ($xml.SelectNodes('//Target[contains(@AfterTargets,"Build")]/Copy').Count -eq 0) '项目存在构建后自动复制。'
        Require ((($xml.SelectNodes('//Compile[@Remove]') | ForEach-Object { $_.Remove }) -join ';') -match 'scripts[\\/]checks') '项目必须排除离线宿主替身。'
    }
    Get-Content -LiteralPath (Join-Path $root '.claude-plugin/plugin.json') -Raw | ConvertFrom-Json | Out-Null
    Get-Content -LiteralPath (Join-Path $root 'templates/project-scripts/deployment-manifest.json.template') -Raw | ConvertFrom-Json | Out-Null
    Require (-not ([IO.File]::ReadAllBytes((Join-Path $root 'scripts/hooks/pre-commit')) -contains [byte]13)) 'shell 钩子应为 LF。'
    Passed 'PowerShell 语法、项目 XML、JSON 与钩子编码'

    $detect=Join-Path $root 'scripts/Detect-GameEngine.ps1'
    $mono=Join-Path $fixture 'Mono 中文 空格'
    New-Pe (Join-Path $mono '游戏.exe')
    Text-File (Join-Path $mono '游戏_Data/Managed/Assembly-CSharp.dll') ''
    Text-File (Join-Path $mono 'UnityPlayer.dll') ''
    Text-File (Join-Path $mono '大型资源.dat') ('x'*4096)
    $result=Run-Script $detect @('-Path',$mono); Good $result 'Mono 候选'
    $data=Json-Of $result
    Require ($data.family -eq 'unity-mono' -and $data.mainExe -like '*游戏.exe' -and -not $data.confirmed) 'Mono 候选或程序选择错误。'
    $il2=Join-Path $fixture 'IL2CPP'
    New-Pe (Join-Path $il2 '真实.exe'); New-Pe (Join-Path $il2 'GameAssembly.dll')
    Text-File (Join-Path $il2 'UnityPlayer.dll') ''
    $metadata=Join-Path $il2 '真实_Data/il2cpp_data/Metadata/global-metadata.dat'
    Text-File $metadata ''
    [IO.File]::WriteAllBytes($metadata,[byte[]](0xaf,0x1b,0xb1,0xfa,29,0,0,0))
    $result=Run-Script $detect @('-Path',$il2); Good $result 'IL2CPP 候选'
    $data=Json-Of $result
    Require ($data.family -eq 'unity-il2cpp' -and $data.version -match '未知' -and -not $data.confirmed) '元数据被错误当成精确版本。'
    $godot=Join-Path $fixture 'Godot'
    New-Pe (Join-Path $godot '真实.exe') 0xaa64
    New-Pe (Join-Path $godot 'launcher.exe') 0x8664 $false 8192
    Text-File (Join-Path $godot '更大文件.dat') ('x'*16384)
    $pack=[byte[]]::new(20); [Text.Encoding]::ASCII.GetBytes('GDPC').CopyTo($pack,0)
    [BitConverter]::GetBytes([uint32]2).CopyTo($pack,4)
    [BitConverter]::GetBytes([uint32]4).CopyTo($pack,8)
    [BitConverter]::GetBytes([uint32]3).CopyTo($pack,12)
    [IO.File]::WriteAllBytes((Join-Path $godot '真实.pck'),$pack)
    $result=Run-Script $detect @('-Path',$godot); Good $result 'Godot 候选'
    $data=Json-Of $result
    Require ($data.family -eq 'godot' -and $data.architecture -eq '0xAA64' -and $data.mainExe -like '*真实.exe' -and $data.version -eq '4.3.0') 'PCK、架构或主程序候选错误。'
    $managed=Join-Path $fixture '托管'
    New-Pe (Join-Path $managed '程序.exe') 0x8664 $true
    $result=Run-Script $detect @('-Path',$managed); Good $result 'CLR 候选'
    Require ((Json-Of $result).family -eq 'dotnet-custom') 'CLR 目录未识别。'
    $unknown=Join-Path $fixture '未知'
    Text-File (Join-Path $unknown '损坏.exe') 'not a PE'
    $result=Run-Script $detect @('-Path',$unknown)
    Require ($result.code -eq 1 -and (Json-Of $result).family -eq 'unknown') '无效 PE 不应认定为原生引擎。'
    Refused (Run-Script $detect @('-Path',(Join-Path $fixture '不存在'))) '不存在目录'
    $junction=Join-Path $unknown '外部入口'
    New-Item -ItemType Junction -Path $junction -Target $mono | Out-Null
    Require ((Run-Script $detect @('-Path',$junction)).code -eq 2) '重解析根路径未拒绝。'
    Require ((Json-Of (Run-Script $detect @('-Path',$unknown))).family -eq 'unknown') '扫描进入了重解析子目录。'
    Remove-Item -LiteralPath $junction -Force; $junction=$null
    Passed '候选探测：Mono、IL2CPP、Godot、CLR、ARM64、无效 PE 与重解析路径'

    $steam=Join-Path $fixture 'Steam 主库'; $library=Join-Path $fixture 'Steam 第二库'
    [IO.Directory]::CreateDirectory((Join-Path $steam 'steamapps/common/游戏 一')) | Out-Null
    [IO.Directory]::CreateDirectory((Join-Path $library 'steamapps/common/游戏 二')) | Out-Null
    $escaped=$library.Replace('\','\\')
    Text-File (Join-Path $steam 'steamapps/libraryfolders.vdf') ('"libraryfolders" { "1" { "path" "'+$escaped+'" } }')
    Text-File (Join-Path $steam 'steamapps/appmanifest_1.acf') '"AppState" { "appid" "1" "name" "中文 游戏一" "buildid" "100" "installdir" "游戏 一" }'
    Text-File (Join-Path $library 'steamapps/appmanifest_2.acf') '"AppState" { "appid" "2" "name" "中文 游戏二" "installdir" "游戏 二" }'
    Text-File (Join-Path $steam 'steamapps/appmanifest_3.acf') '"appid" "3" "name" "中文 未安装" "installdir" "不存在"'
    Text-File (Join-Path $steam 'steamapps/appmanifest_bad.acf') 'broken'
    Text-File (Join-Path $steam 'steamapps/appmanifest_escape.acf') '"appid" "4" "installdir" "../越界"'
    $epic=Join-Path $fixture 'Epic'
    Text-File (Join-Path $epic 'good.item') (@{DisplayName='中文 Epic';InstallLocation=$mono;AppName='e';AppVersionString='1'} | ConvertTo-Json)
    Text-File (Join-Path $epic 'bad.item') '{'
    $find=Join-Path $root 'scripts/Find-Game.ps1'
    $findArgs=@('-Name','中文','-SteamPaths',$steam,'-EpicManifestPath',$epic,'-NoRegistry')
    $result=Run-Script $find $findArgs; Good $result '多商店查找'; $games=@(Json-Of $result)
    Require ($games.Count -eq 4 -and @($games | Where-Object pathExists).Count -eq 3 -and $result.err -match '跳过无效') '多库、清单隔离或目录标记错误。'
    $findArgs[1]='没有这个名称'; $result=Run-Script $find $findArgs
    Require ($result.code -eq 1 -and @(Json-Of $result).Count -eq 0) '无匹配输出应为空数组。'
    Passed '游戏查找：中文空格、多库、无效清单、越界与未安装状态'

    $prism=Join-Path $root 'scripts/Get-Prism.ps1'; $prismDest=Join-Path $fixture '依赖/Prism'
    $result=Run-Script $prism @('-ProjectRoot',$fixture,'-Destination',$prismDest,'-DryRun')
    Good $result 'Prism 预览'; $data=Json-Of $result
    Require ($data.files.Count -eq 5 -and -not(Test-Path -LiteralPath $prismDest)) 'DryRun 创建了目录或计划不完整。'
    Require ((Run-Script $prism @('-ProjectRoot',$fixture,'-Destination',(Join-Path $tempRoot '越界'),'-DryRun')).code -eq 2) 'Prism 越界未拒绝。'
    Require ((Run-Script $prism @('-ProjectRoot',$fixture,'-Destination',$mono,'-DryRun')).code -eq 2) 'Prism 已有目录未拒绝。'
    Passed 'Prism 计划完整性、只预览与覆盖拒绝（未下载）'

    $log=Join-Path $fixture 'Latest.log'
    Text-File $log ([string]::Join([Environment]::NewLine,@('MelonLoader v0.5.0','Game Name: 旧游戏','Game Name: 当前游戏','Game Developer: 厂商','Runtime Type: Mono','Game Engine: Unity v2021.3.1f1','MelonLoader v0.6.0')))
    $result=Run-Script (Join-Path $root 'scripts/Get-MelonLoaderInfo.ps1') @('-LogPath',$log)
    Good $result '日志提取'; $data=Json-Of $result
    Require ($data.gameName -eq '当前游戏' -and $data.loaderVersion -eq '0.6.0' -and $data.runtimeType -eq 'Mono') '未提取最后日志值。'
    $setup=Join-Path $root 'scripts/Test-ModSetup.ps1'
    $result=Run-Script $setup @('-GamePath',$mono,'-ProjectPath',$mono,'-Loader','custom')
    Good $result '自定义设置'; Require ((Json-Of $result).errors -eq 0) '非 .NET 入口被强制要求项目文件。'
    Refused (Run-Script $setup @('-GamePath',$mono,'-ProjectPath',$mono,'-Loader','bepinex-mono')) '缺失声明加载器'
    Text-File (Join-Path $mono 'BepInEx/core/BepInEx.dll') ''
    New-Pe (Join-Path $mono 'Tolk.dll') 0x14c
    Refused (Run-Script $setup @('-GamePath',$mono,'-ProjectPath',$mono,'-Loader','bepinex-mono','-SpeechBackend','tolk','-Architecture','x64')) '语音架构不匹配'
    Text-File (Join-Path $mono 'bad.csproj') '<Project><PropertyGroup><TargetFramework>net8.0</TargetFramework></PropertyGroup><Target AfterTargets="Build"><Copy SourceFiles="a" DestinationFolder="b"/></Target></Project>'
    Refused (Run-Script $setup @('-GamePath',$mono,'-ProjectPath',$mono,'-Loader','bepinex-mono','-ProjectFile',(Join-Path $mono 'bad.csproj'))) '构建后自动复制'
    Passed '日志末值与声明式设置检查，不强制逆向或 .NET 目录'

    $projectScripts=Join-Path $fixture '项目 scripts'
    [IO.Directory]::CreateDirectory($projectScripts) | Out-Null
    foreach($file in Get-ChildItem -LiteralPath (Join-Path $root 'templates/project-scripts') -File -Filter '*.ps1.template'){
        Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $projectScripts ($file.Name -replace '\.template$',''))
    }
    $game=Join-Path $fixture '模拟游戏'; $release=Join-Path $fixture '发行'; $backup=Join-Path $fixture '版本备份'
    Text-File (Join-Path $game 'Game.exe') '游戏版本一'
    Text-File (Join-Path $game 'Mods/main.dll') '原插件'
    Text-File (Join-Path $release 'main.dll') '新插件'; Text-File (Join-Path $release 'extra.dll') '新增插件'
    $originalHash=Hash (Join-Path $game 'Mods/main.dll')
    $manifest=[ordered]@{schema=1;gameExecutable='Game.exe';expectedGameSha256=(Hash (Join-Path $game 'Game.exe'));files=@(
        [ordered]@{source='main.dll';target='Mods/main.dll';expectedSourceSha256=(Hash (Join-Path $release 'main.dll'));expectedOriginalSha256=$originalHash;shared=$false;ownerApproval=$null},
        [ordered]@{source='extra.dll';target='Mods/extra.dll';expectedSourceSha256=(Hash (Join-Path $release 'extra.dll'));expectedOriginalSha256=$null;shared=$false;ownerApproval=$null}
    )}
    $manifestPath=Join-Path $fixture '清单.json'; Text-File $manifestPath ($manifest | ConvertTo-Json -Depth 5)
    $deploy=Join-Path $projectScripts 'Deploy-Mod.ps1'; $restore=Join-Path $projectScripts 'Restore-Mod.ps1'
    $deployArgs=@('-GamePath',$game,'-ReleasePath',$release,'-ManifestPath',$manifestPath,'-BackupDirectory',$backup)
    Good (Run-Script $deploy ($deployArgs+@('-DryRun'))) '部署预览'
    Require (-not(Test-Path -LiteralPath $backup) -and (Hash (Join-Path $game 'Mods/main.dll')) -eq $originalHash) '部署预览改变文件。'
    $manifest.files[1].target='../越界'; Text-File $manifestPath ($manifest | ConvertTo-Json -Depth 5)
    Refused (Run-Script $deploy $deployArgs) '部署越界'
    $manifest.files[1].target='Mods/extra.dll'; $manifest.files[0].shared=$true
    Text-File $manifestPath ($manifest | ConvertTo-Json -Depth 5); Refused (Run-Script $deploy $deployArgs) '共享文件未批准'
    $manifest.files[0].shared=$false; Text-File $manifestPath ($manifest | ConvertTo-Json -Depth 5)
    Good (Run-Script $deploy $deployArgs) '逐文件部署'
    Require ((Hash (Join-Path $game 'Mods/main.dll')) -eq $manifest.files[0].expectedSourceSha256 -and (Test-Path -LiteralPath (Join-Path $game 'Mods/extra.dll'))) '部署内容不符。'
    Require ((Hash (Join-Path $backup 'original/0')) -eq $originalHash) '原件备份丢失。'
    Refused (Run-Script $deploy $deployArgs) '重复版本备份'
    $receipt=Join-Path $backup 'receipt.json'
    Good (Run-Script $restore @('-ReceiptPath',$receipt,'-DryRun')) '恢复预览'
    Text-File (Join-Path $game 'Game.exe') '游戏版本二'; Refused (Run-Script $restore @('-ReceiptPath',$receipt)) '游戏更新恢复'
    Text-File (Join-Path $game 'Game.exe') '游戏版本一'
    Text-File (Join-Path $game 'Mods/main.dll') '其他插件改动'; Refused (Run-Script $restore @('-ReceiptPath',$receipt)) '插件冲突恢复'
    Require (Test-Path -LiteralPath (Join-Path $game 'Mods/extra.dll')) '预检失败却改变另一目标。'
    Copy-Item -LiteralPath (Join-Path $release 'main.dll') -Destination (Join-Path $game 'Mods/main.dll')
    Good (Run-Script $restore @('-ReceiptPath',$receipt)) '恢复原状'
    Require ((Hash (Join-Path $game 'Mods/main.dll')) -eq $originalHash -and -not(Test-Path -LiteralPath (Join-Path $game 'Mods/extra.dll'))) '恢复不完整。'
    Good (Run-Script $restore @('-ReceiptPath',$receipt)) '重复恢复'
    Passed '部署／恢复：预览、越界、共享批准、原件、重复操作与更新冲突'

    $repo=Join-Path $fixture '暂存 中文仓库'; [IO.Directory]::CreateDirectory($repo) | Out-Null
    Good (Run-Process $gitExecutable @('init','--quiet') $repo) '临时 Git'
    $staged=Join-Path $repo '中文 空格.cs'
    Text-File $staged ([string]::Join([Environment]::NewLine,@('// Decompiled with ICSharpCode','class A {}')))
    Good (Run-Process $gitExecutable @('add','--','中文 空格.cs') $repo) '暂存反编译样本'
    Text-File $staged 'class A {}'
    $guard=Join-Path $root 'scripts/hooks/Test-StagedGameCode.ps1'
    Refused (Run-Script $guard @() $repo) '暂存坏内容与工作区干净内容'
    Good (Run-Process $gitExecutable @('add','--','中文 空格.cs') $repo) '更新暂存内容'
    Good (Run-Script $guard @() $repo) '正常中文空格源码'
    Text-File (Join-Path $repo '模块/reverse/private.cs') 'class Private {}'
    Good (Run-Process $gitExecutable @('add','--','模块/reverse/private.cs') $repo) '暂存嵌套私有目录'
    Refused (Run-Script $guard @() $repo) '嵌套逆向目录'
    Text-File (Join-Path $repo 'runtime-logs/run.log') 'diagnostic'
    Good (Run-Process $gitExecutable @('add','--','runtime-logs/run.log') $repo) '暂存诊断日志'
    Refused (Run-Script $guard @() $repo) '运行诊断目录'
    Text-File (Join-Path $repo 'tmp_commit_msg.txt') 'commit message'
    Good (Run-Process $gitExecutable @('add','--','tmp_commit_msg.txt') $repo) '暂存临时提交信息'
    Refused (Run-Script $guard @() $repo) '仓库内临时提交信息文件'
    Text-File (Join-Path $repo '发布/样例.zip') 'archive'
    Good (Run-Process $gitExecutable @('add','--','发布/样例.zip') $repo) '暂存二进制归档'
    Refused (Run-Script $guard @() $repo) '二进制或归档扩展名'
    foreach($removePath in @('模块/reverse/private.cs','runtime-logs/run.log','tmp_commit_msg.txt','发布/样例.zip')){
        Good (Run-Process $gitExecutable @('rm','--cached','-f','--quiet','--',$removePath) $repo) ('清理暂存令牌 '+$removePath)
    }
    Good (Run-Script $guard @() $repo) '清理后正常源码'
    $installer=Join-Path $root 'scripts/Install-GitHooks.ps1'
    $sharedHooks=Join-Path $fixture '共享 hooks'
    Text-File (Join-Path $sharedHooks 'pre-commit') '# shared owner'
    Good (Run-Process $gitExecutable @('config','core.hooksPath',$sharedHooks) $repo) '临时自定义钩子配置'
    Refused (Run-Script $installer @() $repo) '共享或自定义钩子路径'
    Require ((Get-Content -LiteralPath (Join-Path $sharedHooks 'pre-commit') -Raw) -eq '# shared owner') '共享钩子被改变。'
    Good (Run-Process $gitExecutable @('config','--unset','core.hooksPath') $repo) '移除临时钩子配置'
    Text-File (Join-Path $repo '.git/hooks/pre-commit') '# existing owner'
    Refused (Run-Script $installer @() $repo) '已有钩子'
    Remove-Item -LiteralPath (Join-Path $repo '.git/hooks/pre-commit')
    Good (Run-Script $installer @() $repo) '临时钩子安装'; Good (Run-Script $installer @() $repo) '相同钩子重复安装'
    Require (Test-Path -LiteralPath (Join-Path $repo '.git/hooks/Test-StagedGameCode.ps1')) '钩子辅助文件缺失。'
    Passed 'Git 暂存内容检查与已有钩子保护（未安装到实际工作区）'

    $compileDir=Join-Path $fixture '离线编译'; [IO.Directory]::CreateDirectory($compileDir) | Out-Null
    $tag='Check'+[guid]::NewGuid().ToString('N'); $behaviorNs=$tag+'.Behavior'
    $paths=@();$i=0
    foreach($file in @('scripts/checks/TemplateBehavior.cs','templates/shared/Handler.cs.template','templates/shared/Loc.cs.template','templates/shared/SpeechQueue.cs.template')){
        $text=(Get-Content -LiteralPath (Join-Path $root $file) -Raw).Replace('TEST_NAMESPACE',$behaviorNs).Replace('NAMESPACE',$behaviorNs).Replace('FEATURENAME','Focus')
        $target=Join-Path $compileDir ("behavior"+$i+'.cs'); Text-File $target $text; $paths+=$target; $i++
    }
    $types=Add-Type -Path $paths -PassThru -IgnoreWarnings
    $behavior=$types | Where-Object FullName -eq ($behaviorNs+'.TemplateBehavior')
    $behavior.GetMethod('Run').Invoke($null,@()) | Out-Null
    Passed 'C# 行为：同名身份、实时重读、缺失提示、中文资源、FIFO、上限、清理及线程所有者'
    foreach($variant in @('bepinex','melonloader','bepinex-il2cpp','prism')) {
        $ns=$tag+'.'+($variant.Replace('-',''))+'.Mod'; $hostNamespace=$tag+'.'+($variant.Replace('-',''))+'.Host'
        $paths=@();$i=0
        $baseFiles=@('scripts/checks/LoaderStubs.cs','templates/shared/Loc.cs.template','templates/shared/SpeechQueue.cs.template','templates/shared/Handler.cs.template','templates/shared/AccessStateManager.cs.template','templates/shared/ReflectionHelper.cs.template')
        if($variant -eq 'prism'){$baseFiles+=@('templates/bepinex/DebugLogger.cs.template','templates/speech/prism/ScreenReader.cs.template','templates/bepinex/Main.cs.template')}
        else {
            $loader=if($variant -eq 'bepinex-il2cpp'){'bepinex'}else{$variant}
            $baseFiles+=@("templates/$variant/Main.cs.template","templates/$loader/DebugLogger.cs.template","templates/$loader/ModConfig.cs.template","templates/$loader/ScreenReader.cs.template")
        }
        foreach($file in $baseFiles){
            $text=(Get-Content -LiteralPath (Join-Path $root $file) -Raw).Replace('NAMESPACE',$ns).Replace('FEATURENAME','Focus')
            foreach($sdk in @('BepInEx','MelonLoader','UnityEngine','TMPro')){$text=$text.Replace($sdk,$hostNamespace+'.'+$sdk)}
            if($variant -eq 'prism'){$text=$text.Replace('ScreenReader.Initialize();','ScreenReader.Initialize("D:\\example\\prism.dll");')}
            $target=Join-Path $compileDir ($variant+'-'+$i+'.cs'); Text-File $target $text; $paths+=$target; $i++
        }
        $types=Add-Type -Path $paths -PassThru -IgnoreWarnings
        $screen=$types | Where-Object FullName -eq ($ns+'.ScreenReader'); $flags=[Reflection.BindingFlags]'NonPublic,Static'
        if($variant -ne 'prism'){
            $method=$screen.GetMethod('Tolk_Output',$flags)
            $import=[Attribute]::GetCustomAttribute($method,[Runtime.InteropServices.DllImportAttribute])
            Require ($import.CallingConvention -eq [Runtime.InteropServices.CallingConvention]::Cdecl -and $import.CharSet -eq [Runtime.InteropServices.CharSet]::Unicode) 'Tolk 调用约定或编码错误。'
            Require ([Attribute]::GetCustomAttribute($method.ReturnParameter,[Runtime.InteropServices.MarshalAsAttribute]).Value -eq [Runtime.InteropServices.UnmanagedType]::I1) 'Tolk bool 返回封送错误。'
            Require ([Attribute]::GetCustomAttribute($method.GetParameters()[1],[Runtime.InteropServices.MarshalAsAttribute]).Value -eq [Runtime.InteropServices.UnmanagedType]::I1) 'Tolk bool 参数封送错误。'
        } else {
            $output=$screen.GetNestedType('Output',[Reflection.BindingFlags]::NonPublic)
            Require ([Attribute]::GetCustomAttribute($output,[Runtime.InteropServices.UnmanagedFunctionPointerAttribute]).CallingConvention -eq [Runtime.InteropServices.CallingConvention]::Cdecl) 'Prism 调用约定错误。'
            Require ([Attribute]::GetCustomAttribute($output.GetMethod('Invoke').GetParameters()[2],[Runtime.InteropServices.MarshalAsAttribute]).Value -eq [Runtime.InteropServices.UnmanagedType]::I1) 'Prism bool 封送错误。'
            Require ($screen.GetNestedType('Release',[Reflection.BindingFlags]::NonPublic).GetMethod('Invoke').GetParameters().Count -eq 1) 'Prism 释放签名错误。'
        }
    }
    Passed '四种 C# 组合离线编译与 Tolk／Prism ABI 元数据（宿主替身，未调用原生库）'

    $winNs=$tag+'.Windows'; $winDir=Join-Path $compileDir 'windows-speech'
    [IO.Directory]::CreateDirectory($winDir) | Out-Null
    $winPaths=@(); $i=0
    $stub=Join-Path $winDir 'DebugLogger.cs'
    Text-File $stub ("namespace $winNs { public static class DebugLogger { public static void Warn(string message) {} public static void LogScreenReader(string text) {} } }")
    $winPaths+=$stub
    $winSource=@('templates/shared/SpeechQueue.cs.template','templates/shared/ReplayBuffer.cs.template',
        'templates/speech/windows/Zdsr.cs.template','templates/speech/windows/Sapi.cs.template',
        'templates/speech/windows/Nvda.cs.template','templates/speech/windows/ScreenReader.cs.template')
    foreach($file in $winSource){
        $text=(Get-Content -LiteralPath (Join-Path $root $file) -Raw -Encoding UTF8).Replace('NAMESPACE',$winNs)
        $target=Join-Path $winDir ("win"+$i+'.cs'); Text-File $target $text; $winPaths+=$target; $i++
    }
    $harness=Join-Path $winDir 'ReplayHarness.cs'
    Text-File $harness @"
using System;
using System.Collections.Generic;
namespace $winNs
{
    public static class ReplayHarness
    {
        private static void Require(bool value, string message) { if (!value) throw new InvalidOperationException(message); }
        private static void Expect<T>(Action action) where T : Exception
        {
            bool threw = false;
            try { action(); } catch (T) { threw = true; }
            Require(threw, "Expected " + typeof(T).Name);
        }
        public static void Run()
        {
            List<string> said = new List<string>();
            List<bool> interrupts = new List<bool>();
            Action<string, bool> speak = (text, interrupt) => { said.Add(text); interrupts.Add(interrupt); };
            Expect<ArgumentNullException>(() => new ReplayBuffer(null));
            Expect<ArgumentOutOfRangeException>(() => new ReplayBuffer(speak, "x", 0));

            ReplayBuffer buffer = new ReplayBuffer(speak, "empty", 2);
            Require(!buffer.Again(), "empty Again result");
            Require(said.Count == 1 && said[0] == "empty" && interrupts[0], "empty message");
            said.Clear(); interrupts.Clear();
            buffer.Say("line1");
            Require(said.Count == 1 && said[0] == "line1" && interrupts[0] && buffer.Current == "line1", "Say semantics");
            buffer.Say("line2", false);
            Require(said.Count == 2 && said[1] == "line2" && !interrupts[1] && buffer.Current == "line2", "Say queued semantics");
            buffer.Note("line2");
            buffer.Say("line3");
            buffer.Push("menu text", "menu");
            Require(buffer.HasPriority && buffer.Current == "menu text" && said[3] == "menu text" && interrupts[3], "Push semantics");
            buffer.Drop("other");
            Require(buffer.HasPriority && buffer.Current == "menu text", "late Drop must not remove newer priority");
            buffer.Drop("menu");
            Require(!buffer.HasPriority && buffer.Current == "line3", "Drop must restore permanent line");
            Require(buffer.Again() && said[said.Count - 1] == "line3" && interrupts[interrupts.Count - 1], "Again permanent line");
            buffer.Push("new menu", "menu2");
            buffer.Push("newer menu", "menu3");
            buffer.Drop("menu2");
            Require(buffer.Current == "newer menu", "older tag Drop must not remove newer priority");
            buffer.Clear();
            Require(buffer.Current == "" && !buffer.HasPriority && !buffer.Again(), "Clear semantics");
            Require(said[said.Count - 1] == "empty" && interrupts[interrupts.Count - 1], "empty message after Clear");
            buffer.Say("line1");
            buffer.Say("line2");
            buffer.Say("line3");
            Require(buffer.Current == "line3", "latest line after eviction");
            buffer.Clear();
            Require(buffer.Current == "" && !buffer.HasPriority, "Clear after history");
        }
    }
}
"@
    $winPaths+=$harness
    $winTypes=Add-Type -Path $winPaths -PassThru -IgnoreWarnings
    $winScreen=$winTypes | Where-Object FullName -eq ($winNs+'.ScreenReader')
    $winAsm=$winScreen.Assembly
    $privStatic=[Reflection.BindingFlags]'NonPublic,Static'
    $zdsr=$winAsm.GetType($winNs+'.Zdsr'); $sapi=$winAsm.GetType($winNs+'.Sapi'); $nvda=$winAsm.GetType($winNs+'.Nvda')
    $load=$zdsr.GetMethod('LoadLibraryExW',$privStatic)
    $getProc=$zdsr.GetMethod('GetProcAddress',$privStatic)
    Require ([Attribute]::GetCustomAttribute($load,[Runtime.InteropServices.DllImportAttribute]).CharSet -eq [Runtime.InteropServices.CharSet]::Unicode) 'ZDSR LoadLibraryEx 编码错误。'
    Require ([Attribute]::GetCustomAttribute($getProc,[Runtime.InteropServices.DllImportAttribute]).CharSet -eq [Runtime.InteropServices.CharSet]::Ansi) 'ZDSR GetProcAddress 编码错误。'
    $zdsrSpeak=$zdsr.GetNestedType('SpeakDelegate',[Reflection.BindingFlags]::NonPublic)
    Require ([Attribute]::GetCustomAttribute($zdsrSpeak,[Runtime.InteropServices.UnmanagedFunctionPointerAttribute]).CallingConvention -eq [Runtime.InteropServices.CallingConvention]::Winapi) 'ZDSR 调用约定错误。'
    Require ($zdsrSpeak.GetMethod('Invoke').GetParameters().Count -eq 2) 'ZDSR Speak 签名错误。'
    $sapiSpeak=$sapi.GetNestedType('SpeakDelegate',[Reflection.BindingFlags]::NonPublic)
    Require ([Attribute]::GetCustomAttribute($sapiSpeak,[Runtime.InteropServices.UnmanagedFunctionPointerAttribute]).CallingConvention -eq [Runtime.InteropServices.CallingConvention]::StdCall) 'SAPI 调用约定错误。'
    Require ($sapiSpeak.GetMethod('Invoke').GetParameters().Count -eq 4) 'SAPI Speak 签名错误。'
    foreach($pair in @(@('VtRelease',2),@('VtSpeak',20),@('VtGetRate',29),@('VtGetVolume',31))){
        $field=$sapi.GetField($pair[0],$privStatic)
        Require ($field.GetRawConstantValue() -eq $pair[1]) "SAPI vtable 槽位错误：$($pair[0])"
    }
    $nvdaSpeak=$nvda.GetMethod('nvdaController_speakText',$privStatic)
    Require ([Attribute]::GetCustomAttribute($nvdaSpeak,[Runtime.InteropServices.DllImportAttribute]).CharSet -eq [Runtime.InteropServices.CharSet]::Unicode) 'NVDA 字符串编码错误。'
    $replay=$winTypes | Where-Object FullName -eq ($winNs+'.ReplayHarness')
    $replay.GetMethod('Run').Invoke($null,@()) | Out-Null
    Passed 'Windows 直接语音与重读缓冲离线编译、ABI 与行为（宿主替身，未调用原生库）'

    $docChecks=[ordered]@{
        'docs/interaction-form-guide.zh-CN.md'=@('A：游戏已有完整键盘控制','B：有键盘控制但不完整','C：没有完整键盘控制或没有可复用控件模型','可见无障碍面板技能','等待玩家决策','反模式自查')
        'docs/practice-lessons-unity.zh-CN.md'=@('UI Toolkit','Harmony','定时重扫','Input System','sendNavigationEvents','全等比较','CanvasGroup','大小写')
        'docs/practice-lessons-cross-engine.zh-CN.md'=@('DirectInput','脚本型引擎','双进程','全角标点','只写差异')
        'docs/collaboration-guide.zh-CN.md'=@('不可外包事项','审计和修改分开','不把没测写成已验证')
        'docs/il2cpp-reverse-engineering-guide.zh-CN.md'=@('TryCast','Il2CppStructArray','BasePlugin.Load','显式列出')
        'docs/distribution-guide.md'=@('第三方组件与声明样板','归档工具返回成功')
        'docs/git-github-guide.md'=@('git check-ignore','临时提交文件')
        'templates/shared/interaction-form-check.md.template'=@('结论与范围','反模式自查','遗留缺陷')
        'templates/shared/feasibility.md.template'=@('公开资料与测试便捷通道','最贵的三处','交互形态判定')
        'templates/shared/test-questionnaire.md.template'=@('关闭模组时游戏保持原样','尚未实机复测','证据等级')
        'templates/player-docs/README.zh-CN.md'=@('只写当前版本验证过','安装说明样板','第三方组件与声明样板')
        'templates/player-docs/install-guide.zh-CN.md.template'=@('不是游戏官方补丁','卸载与恢复原状','未验证')
        'templates/player-docs/faq.zh-CN.md.template'=@('版本无效','限时选择','不要公开发布')
        'templates/player-docs/third-party-notices.md.template'=@('非官方声明','第三方组件清单','玩家自备组件','构建、分析与测试工具','不是法律意见','Copyright (c) 2026 Nornageste-mh')
    }
    foreach($relative in $docChecks.Keys){
        $docPath=Join-Path $root $relative
        Require (Test-Path -LiteralPath $docPath -PathType Leaf) "旧文档搬入缺少文件：$relative"
        $docText=Get-Content -LiteralPath $docPath -Raw -Encoding UTF8
        Require ($docText -match '[\u4e00-\u9fff]') "搬入文档非中文：$relative"
        foreach($needle in $docChecks[$relative]){ Require ($docText.Contains($needle)) "搬入文档缺少检查点：$relative → $needle" }
    }
    $playerDir=Join-Path $root 'templates/player-docs'
    foreach($file in Get-ChildItem -LiteralPath $playerDir -File | Where-Object Name -Match '\.template$'){
        $text=Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
        Require ($text -notmatch 'winhttp\.dll|BepInEx|NVDA|SAPI') "玩家样板不应写死具体加载器或读屏器：$($file.Name)"
    }
    Require ((Get-Content -LiteralPath (Join-Path $root 'docs/interaction-form-guide.zh-CN.md') -Raw -Encoding UTF8) -match '以主规范为准') '交互形态指南须声明模板优先级。'
    Passed '旧文档搬入：交互形态、可行性、测试问卷、玩家说明与协作证据检查点'
    Write-Output "全部 $($passed.Count) 组检查通过。实际游戏、加载器、读屏器、音频与玩家任务未验证。"
} catch {
    [Console]::Error.WriteLine("整合检查失败：$($_.Exception.Message)")
    [Console]::Error.WriteLine($_.ScriptStackTrace)
    exit 1
} finally {
    # 仅清理本脚本创建的绝对临时目录；先移除已知模拟链接自身。
    if($junction -and (Test-Path -LiteralPath $junction)) {
        $linkFull=[IO.Path]::GetFullPath($junction)
        if($linkFull.StartsWith($fixture+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)){Remove-Item -LiteralPath $linkFull -Force}
    }
    $fixtureFull=[IO.Path]::GetFullPath($fixture)
    $tempPrefix=[IO.Path]::TrimEndingDirectorySeparator($tempRoot)+[IO.Path]::DirectorySeparatorChar
    if($fixtureFull -eq $fixture -and $fixtureFull.StartsWith($tempPrefix,[StringComparison]::OrdinalIgnoreCase) -and
        [IO.Path]::GetFileName($fixtureFull) -match '^access-template-check-[a-f0-9]{32}$' -and
        -not((Get-Item -LiteralPath $fixtureFull -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        Remove-Item -LiteralPath $fixtureFull -Recurse -Force
    } else { [Console]::Error.WriteLine('临时目录未通过清理边界检查，保留原状。') }
    if($restoreOutputEncoding){ try { [Console]::OutputEncoding=$originalOutputEncoding } catch { } }
}
exit 0
