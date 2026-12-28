#Requires -Version 7.0
# Inspect index content, not an unstaged worktree copy. No persistent flag files.
$ErrorActionPreference='Stop'
$gitExecutable=@(Get-Command git -CommandType Application -ErrorAction Stop)[0].Source
function Git-Text([string[]]$Arguments) {
    $start=[Diagnostics.ProcessStartInfo]::new($gitExecutable)
    $start.UseShellExecute=$false; $start.RedirectStandardOutput=$true; $start.RedirectStandardError=$true
    $start.StandardOutputEncoding=[Text.UTF8Encoding]::new($false)
    foreach($argument in $Arguments){$start.ArgumentList.Add($argument)}
    $process=[Diagnostics.Process]::Start($start)
    $stderr=$process.StandardError.ReadToEndAsync()
    $stdout=$process.StandardOutput.ReadToEnd()
    $process.WaitForExit()
    if ($process.ExitCode -ne 0) { throw ('Git 读取失败：' + $stderr.Result) }
    $process.Dispose()
    return $stdout
}
$names=(Git-Text @('diff','--cached','--name-only','-z','--diff-filter=ACMR')).Split([char]0,[StringSplitOptions]::RemoveEmptyEntries)
$scratchNames=@('tmp_commit_msg.txt','tmp_msg.txt','commit_msg.txt','msg.txt','_review_diff.txt')
$binaryExtensions=@('.dll','.exe','.zip','.7z','.nupkg','.pdb','.dmp','.mdmp','.wer')
$blocked=$false
foreach($name in $names) {
    if($name -match '(?i)(^|/)(reverse|decompiled|runtime-logs|extracted-game-assets)/') {
        [Console]::Error.WriteLine("禁止提交私有逆向或运行诊断目录：$name"); $blocked=$true; continue
    }
    $leaf=[IO.Path]::GetFileName($name)
    if($scratchNames -contains $leaf.ToLowerInvariant()) {
        [Console]::Error.WriteLine("仓库内存在临时提交信息或审阅文件，请移出仓库（例如放到 `$env:TEMP）：$name"); $blocked=$true; continue
    }
    $extension=[IO.Path]::GetExtension($leaf).ToLowerInvariant()
    if($binaryExtensions -contains $extension) {
        [Console]::Error.WriteLine("禁止提交二进制、归档或运行诊断文件（$extension）：$name"); $blocked=$true; continue
    }
    if($name -match '(?i)\.cs$') {
        $head=((Git-Text @('show',(':'+$name))) -split '\r?\n' | Select-Object -First 15) -join "\n"
        if($head -match 'Decompiled with (ICSharpCode|JetBrains|dnSpy|dotPeek)|Il2CppDumper|Cpp2ILInjected|// RVA: 0x[0-9A-Fa-f]|// TypeDefIndex:') {
            [Console]::Error.WriteLine("暂存内容含反编译标记：$name"); $blocked=$true
        }
    }
}
if($blocked) { [Console]::Error.WriteLine('请检查暂存清单并移除游戏代码、二进制或临时文件；此检查不是版权范围的完整判定。'); exit 1 }
exit 0
