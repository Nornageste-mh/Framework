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
$blocked=$false
foreach($name in $names) {
    if($name -match '(?i)(^|/)(reverse|decompiled)/') {
        [Console]::Error.WriteLine("禁止提交私有逆向目录：$name"); $blocked=$true; continue
    }
    if($name -match '(?i)\.cs$') {
        $head=((Git-Text @('show',(':'+$name))) -split '\r?\n' | Select-Object -First 15) -join "\n"
        if($head -match 'Decompiled with (ICSharpCode|JetBrains|dnSpy|dotPeek)|Il2CppDumper|Cpp2ILInjected|// RVA: 0x[0-9A-Fa-f]|// TypeDefIndex:') {
            [Console]::Error.WriteLine("暂存内容含反编译标记：$name"); $blocked=$true
        }
    }
}
if($blocked) { [Console]::Error.WriteLine('请检查暂存清单并移除游戏代码；此检查不是版权范围的完整判定。'); exit 1 }
exit 0
