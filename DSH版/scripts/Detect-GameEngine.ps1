#Requires -Version 7.0
<#
.SYNOPSIS
    只读给出游戏引擎候选、版本线索与 PE 架构，不确认运行时兼容。
.DESCRIPTION
    经授权改编自 Game Access Kit 0.1.0，Pyrhame / Access Guild。
    文件列表最多下探三层、最多 10000 项，不进入重解析目录。
    最大程序只是候选，不证明真实运行程序。输出 confirmed=false。
    退出码 0 有候选，1 未知，2 路径错误。只读，不注入、不更改权限。
#>
param(
    [Parameter(Mandatory = $true)][string]$Path
)

$ErrorActionPreference = "Continue"

function Write-Diag($message) {
    [Console]::Error.WriteLine($message)
}

# --- Path validation -------------------------------------------------------

function Has-ReparseAncestor([string]$p) {
    try {
        $probe = [IO.Path]::GetFullPath($p)
        while ($probe) {
            if ((Test-Path -LiteralPath $probe) -and
                ((Get-Item -LiteralPath $probe -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { return $true }
            $probe = [IO.Path]::GetDirectoryName($probe)
        }
    } catch { return $true }
    return $false
}

$rootFull = $null
try {
    $rootFull = [System.IO.Path]::GetFullPath($Path)
} catch {
    Write-Diag "路径无效：$Path，$($_.Exception.Message)"
    exit 2
}
if (-not (Test-Path -LiteralPath $rootFull -PathType Container)) {
    Write-Diag "目录不存在或不是文件夹：$rootFull"
    exit 2
}
$rootFull = $rootFull.TrimEnd('\', '/')
if (Has-ReparseAncestor $rootFull) { Write-Diag '拒绝重解析目录；请提供真实安装路径。'; exit 2 }

# --- Small, safe helpers -----------------------------------------------------

# Join-Path throws when a path segment sits on a drive that is no longer
# connected (seen in find-game.ps1); Path.Combine does not.
function Join-P {
    param([string]$base, [string[]]$parts)
    $result = $base
    foreach ($p in $parts) { $result = [System.IO.Path]::Combine($result, $p) }
    return $result
}

function Test-P([string]$p) {
    try { return (-not (Has-ReparseAncestor $p)) -and (Test-Path -LiteralPath $p) } catch { return $false }
}

function Get-ExistingDir([string]$p) {
    try { if ((Test-P $p) -and (Test-Path -LiteralPath $p -PathType Container)) { return $p } } catch { }
    return $null
}

# Reads a small number of bytes at a given offset without opening the whole file.
function Read-Bytes([string]$path, [long]$offset, [int]$count) {
    try {
        if (Has-ReparseAncestor $path) { return $null }
        $fs = [System.IO.File]::Open($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        try {
            if ($offset -lt 0) {
                if ($fs.Length -lt (-$offset)) { return $null }
                $fs.Seek($offset, [System.IO.SeekOrigin]::End) | Out-Null
            } else {
                if ($fs.Length -lt ($offset + $count)) { return $null }
                $fs.Seek($offset, [System.IO.SeekOrigin]::Begin) | Out-Null
            }
            $buf = New-Object byte[] $count
            $read = $fs.Read($buf, 0, $count)
            if ($read -lt $count) { return $null }
            return $buf
        } finally { $fs.Dispose() }
    } catch {
        return $null
    }
}

function Bytes-ToAscii([byte[]]$b) {
    if ($null -eq $b) { return $null }
    return [System.Text.Encoding]::ASCII.GetString($b)
}

function Read-SmallText([string]$path, [int]$maxBytes = 200000) {
    try {
        if ((Has-ReparseAncestor $path) -or -not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
        $len = (Get-Item -LiteralPath $path).Length
        if ($len -gt $maxBytes) {
            $bytes = Read-Bytes $path 0 $maxBytes
            if ($null -eq $bytes) { return $null }
            return [System.Text.Encoding]::UTF8.GetString($bytes)
        }
        return Get-Content -LiteralPath $path -Raw -Encoding UTF8 -ErrorAction Stop
    } catch {
        return $null
    }
}

# Cheap file version, read from the resource section (Windows does not map the
# whole file to answer this, even for an executable of several hundred MB).
function Get-FileProductVersion([string]$path) {
    try {
        if ((Has-ReparseAncestor $path) -or -not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
        $fvi = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($path)
        if ($fvi.ProductVersion -and $fvi.ProductVersion.Trim()) { return $fvi.ProductVersion.Trim() }
        if ($fvi.FileVersion -and $fvi.FileVersion.Trim()) { return $fvi.FileVersion.Trim() }
        return $null
    } catch {
        return $null
    }
}

# Reads only the PE header: DOS stub offset, COFF header, and (if present) the
# CLR data directory entry. Never reads the rest of the file.
function Get-PeInfo([string]$path) {
    $info = [ordered]@{
        machine   = $null
        bitness   = "unknown"
        isManaged = $false
        error     = $null
    }
    try {
        if ((Has-ReparseAncestor $path) -or -not (Test-Path -LiteralPath $path -PathType Leaf)) {
            $info.error = "file not found"
            return [pscustomobject]$info
        }
        $fs = [System.IO.File]::Open($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        try {
            $br = New-Object System.IO.BinaryReader($fs)
            $fs.Seek(0, [System.IO.SeekOrigin]::Begin) | Out-Null
            $dosSig = $br.ReadUInt16()
            if ($dosSig -ne 0x5A4D) { $info.error = "not a PE file (no MZ signature)"; return [pscustomobject]$info }
            $fs.Seek(0x3C, [System.IO.SeekOrigin]::Begin) | Out-Null
            $peOffset = $br.ReadUInt32()
            $fs.Seek($peOffset, [System.IO.SeekOrigin]::Begin) | Out-Null
            $peSig = $br.ReadUInt32()
            if ($peSig -ne 0x00004550) { $info.error = "not a PE file (no PE signature)"; return [pscustomobject]$info }
            $machine = $br.ReadUInt16()
            $info.machine = ('0x{0:X4}' -f $machine)
            switch ($machine) {
                0x014c  { $info.bitness = "32-bit" }
                0x8664  { $info.bitness = "64-bit" }
                0xAA64  { $info.bitness = "64-bit" }
                0x01c4  { $info.bitness = "32-bit" }
                default { $info.bitness = "unknown" }
            }
            $br.ReadUInt16() | Out-Null           # NumberOfSections
            $br.ReadUInt32() | Out-Null           # TimeDateStamp
            $br.ReadUInt32() | Out-Null           # PointerToSymbolTable
            $br.ReadUInt32() | Out-Null           # NumberOfSymbols
            $sizeOfOptionalHeader = $br.ReadUInt16()
            $br.ReadUInt16() | Out-Null           # Characteristics
            if ($sizeOfOptionalHeader -gt 0) {
                $optStart = $fs.Position
                $magic = $br.ReadUInt16()
                $isPE32Plus = ($magic -eq 0x20b)
                $dirOffset = if ($isPE32Plus) { 112 } else { 96 }
                $clrEntryOffset = $optStart + $dirOffset + (14 * 8)  # data directory #14 = CLR header
                if (($magic -eq 0x10b -or $magic -eq 0x20b) -and
                    ($clrEntryOffset + 8) -le ($optStart + $sizeOfOptionalHeader) -and
                    ($clrEntryOffset + 8) -le $fs.Length) {
                    $fs.Seek($clrEntryOffset, [System.IO.SeekOrigin]::Begin) | Out-Null
                    $clrRva = $br.ReadUInt32()
                    $clrSize = $br.ReadUInt32()
                    if ($clrRva -ne 0 -and $clrSize -ne 0) { $info.isManaged = $true }
                }
            }
        } finally {
            if ($br) { $br.Dispose() }; $fs.Dispose()
        }
    } catch {
        $info.error = $_.Exception.Message
    }
    return [pscustomobject]$info
}

# Picks the most likely "real game" executable out of several candidates:
# drops known launchers/installers/crash handlers, then keeps the largest file.
$MainExeBlocklist = '(?i)(launcher|setup|unins|crashreport|crashhandler|redist|vcredist|directx|dotnetfx|prelauncher|benchmark|battleye|eac(launcher)?|epicwebhelper|unrealcefsubprocess|bootstrappackagedgame|_be\.exe$|helper\.exe$|updater|patcher|configurator|dxsetup|dxwebsetup|vc_redist|_tablet\.exe$)'

function Select-MainExe($candidates) {
    if (-not $candidates -or $candidates.Count -eq 0) { return $null }
    $candidates = @($candidates | Where-Object { -not $_.PSIsContainer -and $_.Extension -ieq ".exe" })
    $filtered = @($candidates | Where-Object { $_.Name -notmatch $MainExeBlocklist })
    $pool = if ($filtered.Count -gt 0) { $filtered } else { $candidates }
    return ($pool | Sort-Object Length -Descending | Select-Object -First 1)
}

# --- Build the file listing once: top level, and up to 3 levels down ---------

$scanIncomplete = $false
$topEntries = @()
try { $topEntries = @(Get-ChildItem -LiteralPath $rootFull -Force -ErrorAction Stop | Select-Object -First 10001) }
catch { Write-Diag "根目录不可读：$rootFull，$($_.Exception.Message)" }
if ($topEntries.Count -gt 10000) { $scanIncomplete = $true; $topEntries = @($topEntries | Select-Object -First 10000) }
$topEntries = @($topEntries | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) })

$topDirs = @($topEntries | Where-Object { $_.PSIsContainer })
$topFiles = @($topEntries | Where-Object { -not $_.PSIsContainer })

$deepEntries = @()
$entryList = [Collections.Generic.List[object]]::new()
$queue = [Collections.Generic.Queue[object]]::new()
$queue.Enqueue(@{ path=$rootFull; depth=0 })
while ($queue.Count -gt 0 -and $entryList.Count -lt 10000) {
    $node = $queue.Dequeue()
    try { $children = @(Get-ChildItem -LiteralPath $node.path -Force -ErrorAction Stop | Select-Object -First 10001) }
    catch { $scanIncomplete = $true; Write-Diag "目录不可读：$($node.path)"; continue }
    foreach ($child in $children) {
        if (($child.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
        $entryList.Add($child)
        if ($child.PSIsContainer -and $node.depth -lt 3) {
            $queue.Enqueue(@{ path=$child.FullName; depth=($node.depth + 1) })
        } elseif ($child.PSIsContainer) { $scanIncomplete = $true }
        if ($entryList.Count -ge 10000) { $scanIncomplete = $true; break }
    }
}
$deepEntries = $entryList.ToArray()

$deepFiles = @($deepEntries | Where-Object { -not $_.PSIsContainer })
$deepDirs = @($deepEntries | Where-Object { $_.PSIsContainer })

function DeepFiles-Like([string]$pattern) { return @($deepFiles | Where-Object { $_.Name -like $pattern }) }
function DeepDirs-Like([string]$pattern) { return @($deepDirs | Where-Object { $_.Name -like $pattern }) }
function DeepFiles-InDir($dir) { return @($deepFiles | Where-Object { $_.DirectoryName -eq $dir.FullName }) }

# --- Collected matches: the chosen one wins, the rest become candidates ------

$engineMatches = New-Object System.Collections.Generic.List[object]

function Add-Match($family, $engine, $version, $bitness, $mainExe, [string[]]$evidence, [int]$strength) {
    $engineMatches.Add([pscustomobject]@{
        family   = $family
        engine   = $engine
        version  = $version
        bitness  = $bitness
        mainExe  = $mainExe
        evidence = @($evidence)
        strength = $strength
    })
}

# =============================================================================
# 1. Unity (Mono or IL2CPP)
# =============================================================================
$unityDataDirs = @($topDirs | Where-Object { $_.Name -like "*_Data" })
foreach ($dataDir in $unityDataDirs) {
    $gameBase = $dataDir.Name.Substring(0, $dataDir.Name.Length - 5)  # strip "_Data"
    $exePath = Join-P $rootFull @("$gameBase.exe")
    $unityPlayerDll = Join-P $rootFull @("UnityPlayer.dll")
    if (-not (Test-P $unityPlayerDll)) { continue }  # not actually Unity, coincidental "*_Data" name

    $il2cppMeta = Join-P $dataDir.FullName @("il2cpp_data", "Metadata", "global-metadata.dat")
    $gameAssembly = Join-P $rootFull @("GameAssembly.dll")
    $managedDir = Join-P $dataDir.FullName @("Managed")

    $mainExeItem = if (Test-P $exePath) { Get-Item -LiteralPath $exePath } else { Select-MainExe $topFiles }

    if ((Test-P $gameAssembly) -and (Test-P $il2cppMeta)) {
        $version = $null
        $versionSource = $null
        $fviVersion = Get-FileProductVersion $unityPlayerDll
        $metaBytes = Read-Bytes $il2cppMeta 0 8
        $metaVersionText = $null
        if ($metaBytes) {
            $magic = $metaBytes[0..3]
            $expected = [byte[]](0xAF, 0x1B, 0xB1, 0xFA)
            if (($magic -join ',') -eq ($expected -join ',')) {
                $metaVersion = [System.BitConverter]::ToUInt32($metaBytes, 4)
                $metaVersionText = "元数据格式版本 $metaVersion；不推断精确 Unity 版本"
            }
        }
        if ($fviVersion) { $version = $fviVersion; $versionSource = "UnityPlayer.dll file version" }
        elseif ($metaVersionText) { $version = "未知；元数据版本不能代替精确 Unity 版本"; $versionSource = $metaVersionText }
        else { $version = "未知；请查当前日志、对应引擎参考或精确版本源" }

        $peInfo = Get-PeInfo $gameAssembly
        Add-Match "unity-il2cpp" "Unity (IL2CPP)" $version $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) `
            @($gameAssembly, $il2cppMeta, $unityPlayerDll, "version source: $versionSource") 2
    } elseif (Test-P $managedDir) {
        $version = Get-FileProductVersion $unityPlayerDll
        $versionSource = "UnityPlayer.dll file version"
        if (-not $version) {
            $ggm = Join-P $dataDir.FullName @("globalgamemanagers")
            $head = Read-Bytes $ggm 0 200
            if ($head) {
                $text = [System.Text.Encoding]::ASCII.GetString($head) -replace '[^\x20-\x7E]', '.'
                $m = [regex]::Match($text, '\d{4}\.\d+\.\d+[a-z]\d+')
                if ($m.Success) { $version = $m.Value; $versionSource = "globalgamemanagers header text" }
            }
        }
        if (-not $version) { $version = "未知；请查当前日志、对应引擎参考或精确版本源" }

        $asmCSharp = Join-P $managedDir @("Assembly-CSharp.dll")
        $evidence = @($managedDir, $unityPlayerDll)
        if (Test-P $asmCSharp) { $evidence += $asmCSharp }
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        Add-Match "unity-mono" "Unity (Mono)" $version $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) `
            $evidence 2
    }
}

# =============================================================================
# 2. Godot
# =============================================================================
$pckFiles = @($topFiles | Where-Object { $_.Extension -ieq ".pck" })
if ($pckFiles.Count -gt 0) {
    $pck = $pckFiles[0]
    $head = Read-Bytes $pck.FullName 0 20
    if ($head -and (Bytes-ToAscii $head[0..3]) -eq "GDPC") {
        $formatVersion = [System.BitConverter]::ToUInt32($head, 4)
        $major = [System.BitConverter]::ToUInt32($head, 8)
        $minor = [System.BitConverter]::ToUInt32($head, 12)
        $patch = [System.BitConverter]::ToUInt32($head, 16)
        $version = if ($major -gt 0 -or $minor -gt 0) { "$major.$minor.$patch" }
                   else { "未知；包格式 $formatVersion 不代替引擎版本" }
        $mainExeItem = Select-MainExe $topFiles
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        Add-Match "godot" "Godot" $version $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) `
            @($pck.FullName, "GDPC header read directly from the pack") 2
    }
}
if (-not ($engineMatches | Where-Object { $_.family -eq "godot" })) {
    # No standalone .pck: check whether the pack is embedded in the main exe
    # (its last 4 bytes are the GDPC magic). Only the trailer is read.
    $exeCandidates = @($topFiles | Where-Object { $_.Extension -ieq ".exe" })
    $mainExeItem = Select-MainExe $exeCandidates
    if ($mainExeItem) {
        $tail = Read-Bytes $mainExeItem.FullName (-4) 4
        if ($tail -and (Bytes-ToAscii $tail) -eq "GDPC") {
            $peInfo = Get-PeInfo $mainExeItem.FullName
            Add-Match "godot" "Godot" "未知；请查当前日志、对应引擎参考或精确版本源" `
                $peInfo.bitness $mainExeItem.FullName `
                @("$($mainExeItem.FullName): last 4 bytes are the GDPC magic") 2
        }
    }
}

# =============================================================================
# 3. GameMaker
# =============================================================================
$dataWin = Join-P $rootFull @("data.win")
if (Test-P $dataWin) {
    $head = Read-Bytes $dataWin 0 12
    if ($head -and (Bytes-ToAscii $head[0..3]) -eq "FORM") {
        $evidence = @($dataWin)
        $optionsIni = Join-P $rootFull @("options.ini")
        if (Test-P $optionsIni) { $evidence += $optionsIni }
        $mainExeItem = Select-MainExe $topFiles
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        Add-Match "gamemaker" "GameMaker" "未知；请查当前日志、对应引擎参考或精确版本源" `
            $peInfo.bitness $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) $evidence 2
    }
}

# =============================================================================
# 4. RPG Maker family / web / Ren'Py (rpgmaker-web-vn)
# =============================================================================

# RGSS: RPG Maker XP / VX / VX Ace
$gameIni = Join-P $rootFull @("Game.ini")
if (Test-P $gameIni) {
    $iniText = Read-SmallText $gameIni
    if ($iniText -match '(?im)^\s*Library\s*=\s*(.+)$') {
        $library = $Matches[1].Trim()
        $dataDir = Get-ExistingDir (Join-P $rootFull @("Data"))
        $rgssVersion = "未知；请查当前日志、对应引擎参考或精确版本源"
        $evidence = @($gameIni)
        if ($dataDir) {
            if (@(Get-ChildItem -LiteralPath $dataDir -Filter "*.rvdata2" -ErrorAction SilentlyContinue).Count -gt 0) { $rgssVersion = "RPG Maker VX Ace (RGSS3)" }
            elseif (@(Get-ChildItem -LiteralPath $dataDir -Filter "*.rvdata" -ErrorAction SilentlyContinue).Count -gt 0) { $rgssVersion = "RPG Maker VX (RGSS2)" }
            elseif (@(Get-ChildItem -LiteralPath $dataDir -Filter "*.rxdata" -ErrorAction SilentlyContinue).Count -gt 0) { $rgssVersion = "RPG Maker XP (RGSS1)" }
            $evidence += $dataDir
        }
        $mkxpJson = Join-P $rootFull @("mkxp.json")
        $engineName = "RPG Maker (RGSS), library $library"
        if (Test-P $mkxpJson) { $engineName = "RGSS game running on mkxp-z, library $library"; $evidence += $mkxpJson }
        $mainExeItem = Select-MainExe $topFiles
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        Add-Match "rpgmaker-web-vn" $engineName $rgssVersion $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) $evidence 2
    }
}

# RPG Maker MV: www/index.html + www/js/rpg_core.js
$mvCore = Join-P $rootFull @("www", "js", "rpg_core.js")
if (Test-P $mvCore) {
    $text = Read-SmallText $mvCore
    $version = "未知；请查当前日志、对应引擎参考或精确版本源"
    if ($text -and ($text -match 'Utils\.RPGMAKER_VERSION\s*=\s*"([\d\.]+)"')) { $version = "MV $($Matches[1])" }
    $nwExe = @($topFiles | Where-Object { $_.Extension -ieq ".exe" })
    $mainExeItem = Select-MainExe $nwExe
    $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
    Add-Match "rpgmaker-web-vn" "RPG Maker MV (NW.js)" $version $peInfo.bitness `
        $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($mvCore, (Join-P $rootFull @("www", "index.html"))) 2
}

# RPG Maker MZ: no www/, rmmz_core.js at the root's js folder
$mzCore = Join-P $rootFull @("js", "rmmz_core.js")
if (Test-P $mzCore) {
    $text = Read-SmallText $mzCore
    $version = "未知；请查当前日志、对应引擎参考或精确版本源"
    if ($text -and ($text -match 'Utils\.RPGMAKER_VERSION\s*=\s*"([\d\.]+)"')) { $version = "MZ $($Matches[1])" }
    $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
    $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
    Add-Match "rpgmaker-web-vn" "RPG Maker MZ (NW.js)" $version $peInfo.bitness `
        $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($mzCore, (Join-P $rootFull @("index.html"))) 2
}

# Generic NW.js or Electron, when it is not RPG Maker
if (-not ($engineMatches | Where-Object { $_.family -eq "rpgmaker-web-vn" })) {
    $nwDll = Join-P $rootFull @("nw.dll")
    $appAsar = Join-P $rootFull @("resources", "app.asar")
    $appFolder = Get-ExistingDir (Join-P $rootFull @("resources", "app"))
    if (Test-P $nwDll) {
        $pkgJson = Join-P $rootFull @("package.json")
        $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        $evidence = @($nwDll)
        if (Test-P $pkgJson) { $evidence += $pkgJson }
        Add-Match "rpgmaker-web-vn" "NW.js (HTML game)" "未知；请查当前日志、对应引擎参考或精确版本源" `
            $peInfo.bitness $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) $evidence 2
    } elseif ((Test-P $appAsar) -or $appFolder) {
        $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        Add-Match "rpgmaker-web-vn" "Electron (HTML game)" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) `
            @($(if (Test-P $appAsar) { $appAsar } else { $appFolder })) 2
    }
}

# Ren'Py
$renpyDir = Get-ExistingDir (Join-P $rootFull @("renpy"))
$gameDir = Get-ExistingDir (Join-P $rootFull @("game"))
if ($renpyDir -and $gameDir) {
    $hasRpy = @(Get-ChildItem -LiteralPath $gameDir -Filter "*.rpy*" -ErrorAction SilentlyContinue).Count -gt 0
    if ($hasRpy) {
        $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        Add-Match "rpgmaker-web-vn" "Ren'Py" "未知；请查当前日志、对应引擎参考或精确版本源" `
            $peInfo.bitness $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($renpyDir, $gameDir) 2
    }
}

# =============================================================================
# 5. Unreal Engine (3, 4, 5)
# =============================================================================
$winBinDirs = @($deepDirs | Where-Object { $_.FullName -match '(?i)\\Binaries\\(Win64|Win32)$' })
foreach ($binDir in $winBinDirs) {
    $exesHere = @(DeepFiles-InDir $binDir | Where-Object { $_.Extension -ieq ".exe" })
    if ($exesHere.Count -eq 0) { continue }
    $mainExeItem = Select-MainExe $exesHere
    if (-not $mainExeItem) { continue }

    $projectDir = $binDir.Parent.Parent  # <root>\<Project>\Binaries\Win64 -> <Project>
    $paksDir = Get-ExistingDir (Join-P $projectDir.FullName @("Content", "Paks"))
    $cookedPC = Get-ExistingDir (Join-P $projectDir.FullName @("CookedPC"))
    $cookedPCConsole = Get-ExistingDir (Join-P $projectDir.FullName @("CookedPCConsole"))

    if ($paksDir) {
        $pakFiles = @(Get-ChildItem -LiteralPath $paksDir -Filter "*.pak" -ErrorAction SilentlyContinue)
        $utocFiles = @(Get-ChildItem -LiteralPath $paksDir -Filter "*.utoc" -ErrorAction SilentlyContinue)
        if (($pakFiles.Count -gt 0) -or ($utocFiles.Count -gt 0)) {
            $productVersion = Get-FileProductVersion $mainExeItem.FullName
            $version = "未知；程序产品版本 $productVersion 不一定是虚幻引擎版本"
            if (-not $productVersion) {
                $version = "未知；请查当前日志、对应引擎参考或精确版本源"
            }
            $engineName = if ($utocFiles.Count -gt 0) { "Unreal Engine (IoStore present: UE4 late builds or UE5)" } else { "Unreal Engine 4 or 5" }
            $peInfo = Get-PeInfo $mainExeItem.FullName
            Add-Match "unreal" $engineName $version $peInfo.bitness $mainExeItem.FullName `
                @($mainExeItem.FullName, $paksDir) 2
        }
    } elseif ($cookedPC -or $cookedPCConsole) {
        $peInfo = Get-PeInfo $mainExeItem.FullName
        Add-Match "unreal" "Unreal Engine 3" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness `
            $mainExeItem.FullName @($mainExeItem.FullName, $(if ($cookedPC) { $cookedPC } else { $cookedPCConsole })) 2
    }
}

# =============================================================================
# 6. script-extender-engines: Bethesda, REDengine 3/4, RE Engine, Source, OpenMW
# =============================================================================

# Bethesda Creation Engine
$dataDir = Get-ExistingDir (Join-P $rootFull @("Data"))
if ($dataDir) {
    $esm = @(Get-ChildItem -LiteralPath $dataDir -Filter "*.esm" -ErrorAction SilentlyContinue)
    $ba2 = @(Get-ChildItem -LiteralPath $dataDir -Filter "*.ba2" -ErrorAction SilentlyContinue)
    $bsa = @(Get-ChildItem -LiteralPath $dataDir -Filter "*.bsa" -ErrorAction SilentlyContinue)
    if ($esm.Count -gt 0 -and ($ba2.Count -gt 0 -or $bsa.Count -gt 0)) {
        $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        $archiveEv = if ($ba2.Count -gt 0) { $ba2[0].FullName } else { $bsa[0].FullName }
        $version = if ($mainExeItem) { Get-FileProductVersion $mainExeItem.FullName } else { $null }
        if (-not $version) { $version = "未知；请查当前日志、对应引擎参考或精确版本源" }
        Add-Match "script-extender-engines" "Bethesda Creation Engine" $version `
            $peInfo.bitness $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($esm[0].FullName, $archiveEv) 2
    } elseif ($topFiles | Where-Object { $_.Name -match '(?i)CreationKit' }) {
        # The Creation Kit editor, not a shipped game: Data has no master file of its own.
        $exeItem = ($topFiles | Where-Object { $_.Name -match '(?i)CreationKit' } | Select-Object -First 1)
        $peInfo = Get-PeInfo $exeItem.FullName
        Add-Match "script-extender-engines" "Bethesda Creation Engine (Creation Kit editor, not a shipped game)" "未知；请查当前日志、对应引擎参考或精确版本源" `
            $peInfo.bitness $exeItem.FullName @($exeItem.FullName, "$dataDir has no *.esm: this looks like the editor install, not the game") 1
    }
}

# REDengine 3 (The Witcher 3) and its REDkit toolset
$binX64 = Get-ExistingDir (Join-P $rootFull @("bin", "x64"))
$contentDir = Get-ExistingDir (Join-P $rootFull @("content"))
if ($binX64 -and $contentDir) {
    $content0 = Get-ExistingDir (Join-P $contentDir @("content0"))
    if ($content0) {
        $exesHere = @(Get-ChildItem -LiteralPath $binX64 -Filter "*.exe" -ErrorAction SilentlyContinue)
        $mainExeItem = Select-MainExe $exesHere
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        $version = if ($mainExeItem) { Get-FileProductVersion $mainExeItem.FullName } else { $null }
        if (-not $version) { $version = "未知；请查当前日志、对应引擎参考或精确版本源" }
        Add-Match "script-extender-engines" "REDengine 3 (The Witcher 3)" $version `
            $peInfo.bitness $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($binX64, $content0) 2
    }
}
$binX64RedKit = Get-ExistingDir (Join-P $rootFull @("bin", "x64_RedKit"))
$r4data = Get-ExistingDir (Join-P $rootFull @("r4data"))
if ($binX64RedKit -and $r4data) {
    $editorExe = Join-P $binX64RedKit @("editor.exe")
    $peInfo = if (Test-P $editorExe) { Get-PeInfo $editorExe } else { [pscustomobject]@{ bitness = "unknown" } }
    Add-Match "script-extender-engines" "REDengine 3 (REDkit toolset, not the shipped game)" "未知；请查当前日志、对应引擎参考或精确版本源" `
        $peInfo.bitness $(if (Test-P $editorExe) { $editorExe } else { $null }) @($binX64RedKit, $r4data) 2
}

# REDengine 4 (Cyberpunk 2077)
$archiveContent = Get-ExistingDir (Join-P $rootFull @("archive", "pc", "content"))
if ($binX64 -and $archiveContent) {
    $exesHere = @(Get-ChildItem -LiteralPath $binX64 -Filter "*.exe" -ErrorAction SilentlyContinue)
    $mainExeItem = Select-MainExe $exesHere
    $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
    $version = if ($mainExeItem) { Get-FileProductVersion $mainExeItem.FullName } else { $null }
    if (-not $version) { $version = "未知；请查当前日志、对应引擎参考或精确版本源" }
    Add-Match "script-extender-engines" "REDengine 4 (Cyberpunk 2077)" $version $peInfo.bitness `
        $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($binX64, $archiveContent) 2
}

# RE Engine (Capcom)
$reChunk = Join-P $rootFull @("re_chunk_000.pak")
if (Test-P $reChunk) {
    $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
    $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
    Add-Match "script-extender-engines" "RE Engine" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness `
        $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($reChunk) 2
}

# Source / Source 2 (Valve)
$gameInfoFiles = @($topDirs | ForEach-Object { Join-P $_.FullName @("gameinfo.txt") } | Where-Object { Test-P $_ })
$gameInfoGi = @($topDirs | ForEach-Object { Join-P $_.FullName @("gameinfo.gi") } | Where-Object { Test-P $_ })
if ($gameInfoFiles.Count -gt 0) {
    $vpk = @($deepFiles | Where-Object { $_.Extension -ieq ".vpk" })
    if ($vpk.Count -gt 0) {
        $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
        $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
        Add-Match "script-extender-engines" "Source" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($gameInfoFiles[0], $vpk[0].FullName) 2
    }
} elseif ($gameInfoGi.Count -gt 0) {
    $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
    $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
    Add-Match "script-extender-engines" "Source 2" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness `
        $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($gameInfoGi[0]) 2
}

# OpenMW
$openMwExe = Join-P $rootFull @("openmw.exe")
if (Test-P $openMwExe) {
    $peInfo = Get-PeInfo $openMwExe
    Add-Match "script-extender-engines" "OpenMW" "未知；请查当前日志、对应引擎参考或精确版本源" `
        $peInfo.bitness $openMwExe @($openMwExe) 2
}

# =============================================================================
# 7. dotnet-custom: a managed main exe, or a modern apphost+dll+runtimeconfig
# =============================================================================
if (-not ($engineMatches | Where-Object { $_.strength -eq 2 })) {
    $rootExes = @($topFiles | Where-Object { $_.Extension -ieq ".exe" })
    foreach ($exe in $rootExes) {
        if ($exe.Name -match $MainExeBlocklist) { continue }
        $baseName = [System.IO.Path]::GetFileNameWithoutExtension($exe.Name)
        $siblingDll = Join-P $rootFull @("$baseName.dll")
        $runtimeConfig = Join-P $rootFull @("$baseName.runtimeconfig.json")
        $peInfo = Get-PeInfo $exe.FullName

        $isModernDotnet = (Test-P $siblingDll) -and (Test-P $runtimeConfig)
        $isOldManaged = $peInfo.isManaged -and -not $isModernDotnet

        if ($isModernDotnet -or $isOldManaged) {
            $evidence = @($exe.FullName)
            $tfm = $null
            if (Test-P $runtimeConfig) {
                $evidence += $runtimeConfig
                $cfgText = Read-SmallText $runtimeConfig
                if ($cfgText -and ($cfgText -match '"tfm"\s*:\s*"([^"]+)"')) { $tfm = $Matches[1] }
            }

            $fnaDll = Join-P $rootFull @("FNA.dll")
            $monoGameDll = Join-P $rootFull @("MonoGame.Framework.dll")
            $xnaPipeline = @($topFiles | Where-Object { $_.Name -match '(?i)^Microsoft\.Xna\.Framework' })

            $engineName = ".NET (custom engine)"
            if (Test-P $fnaDll) { $engineName = "FNA"; $evidence += $fnaDll }
            elseif (Test-P $monoGameDll) { $engineName = "MonoGame"; $evidence += $monoGameDll }
            elseif ($xnaPipeline.Count -gt 0 -and $isOldManaged) { $engineName = "XNA"; $evidence += $xnaPipeline[0].FullName }

            $version = if ($tfm) { $tfm } elseif ($engineName -eq "XNA") { "XNA 4.0 (Framework resolved from the GAC)" } else { "未知；请查当前日志、对应引擎参考或精确版本源" }
            Add-Match "dotnet-custom" $engineName $version $peInfo.bitness $exe.FullName $evidence 2
            break
        }
    }
}

# Self-contained modern .NET with no apphost exe at the root: the game ships its
# own private runtime folder (a "dotnet\dotnet.exe" host) and is started by a
# shell script that runs "dotnet <name>.dll" (seen on tModLoader).
if (-not ($engineMatches | Where-Object { $_.strength -eq 2 })) {
    $rootConfigs = @($topFiles | Where-Object { $_.Name -like "*.runtimeconfig.json" })
    foreach ($cfg in $rootConfigs) {
        $baseName = $cfg.Name -replace '\.runtimeconfig\.json$', ''
        $gameDll = Join-P $rootFull @("$baseName.dll")
        if (-not (Test-P $gameDll)) { continue }
        $privateHost = Join-P $rootFull @("dotnet", "dotnet.exe")
        $evidence = @($gameDll, $cfg.FullName)
        $mainExe = $null
        if (Test-P $privateHost) {
            $evidence += "$privateHost (private runtime; actually run as: dotnet.exe $baseName.dll)"
            $mainExe = $privateHost
        } else {
            $evidence += "no apphost exe and no bundled dotnet\dotnet.exe found; check the game's own start script for how it is launched"
        }
        $cfgText = Read-SmallText $cfg.FullName
        $tfm = $null
        if ($cfgText -and ($cfgText -match '"tfm"\s*:\s*"([^"]+)"')) { $tfm = $Matches[1] }
        $version = if ($tfm) { $tfm } else { "未知；请查当前日志、对应引擎参考或精确版本源" }
        $peInfo = if ($mainExe) { Get-PeInfo $mainExe } else { [pscustomobject]@{ bitness = "unknown" } }
        Add-Match "dotnet-custom" ".NET (custom engine, no apphost at the root)" $version $peInfo.bitness $mainExe $evidence 2
        break
    }
}

# =============================================================================
# 8. emulation
# =============================================================================
if (-not ($engineMatches | Where-Object { $_.strength -eq 2 })) {
    $emulatorNames = @{
        "EmuHawk.exe"       = "BizHawk (EmuHawk)"
        "retroarch.exe"     = "RetroArch"
        "Dolphin.exe"       = "Dolphin"
        "mGBA.exe"          = "mGBA"
        "Mesen.exe"         = "Mesen 2"
        "PCSX2-qt.exe"      = "PCSX2"
        "rpcs3.exe"         = "RPCS3"
        "PPSSPPWindows64.exe" = "PPSSPP"
        "vba.exe"           = "VBA-ReRecording"
    }
    foreach ($name in $emulatorNames.Keys) {
        $found = $topFiles | Where-Object { $_.Name -ieq $name } | Select-Object -First 1
        if ($found) {
            $peInfo = Get-PeInfo $found.FullName
            Add-Match "emulation" $emulatorNames[$name] "未知；请查当前日志、对应引擎参考或精确版本源" `
                $peInfo.bitness $found.FullName @($found.FullName) 2
            break
        }
    }
    # Decompilation ports: an .o2r/.otr archive, or a WiiCompiled-style recomp.yml + MAP.txt
    if (-not ($engineMatches | Where-Object { $_.family -eq "emulation" })) {
        $o2r = @($topFiles | Where-Object { $_.Extension -in ".o2r", ".otr" })
        $recompYml = Join-P $rootFull @("recomp.yml")
        if ($o2r.Count -gt 0) {
            $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
            $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
            Add-Match "emulation" "Decompilation port (HarbourMasters/N64Recomp-style)" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness `
                $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($o2r[0].FullName) 2
        } elseif (Test-P $recompYml) {
            $mainExeItem = Select-MainExe (@($topFiles | Where-Object { $_.Extension -ieq ".exe" }))
            $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }
            Add-Match "emulation" "Static recompilation (WiiCompiled-style)" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness `
                $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($recompYml) 2
        }
    }
}

# =============================================================================
# 9. scripted: Lua, Python or Squirrel shipped as plain script files
# =============================================================================
if (-not ($engineMatches | Where-Object { $_.strength -eq 2 })) {
    $luaDll = DeepFiles-Like "lua5*.dll"
    $pythonDll = DeepFiles-Like "python3*.dll"
    $looseLua = DeepFiles-Like "*.lua"
    $looseSquirrel = DeepFiles-Like "*.nut"
    $loosePy = DeepFiles-Like "*.py"

    # Prefer a root exe; a game with no exe at the root (the script DLL is nested,
    # for example under Game\Bin) falls back to the largest exe found anywhere
    # within 3 levels down.
    $rootExeCandidates = @($topFiles | Where-Object { $_.Extension -ieq ".exe" })
    $mainExeItem = if ($rootExeCandidates.Count -gt 0) { Select-MainExe $rootExeCandidates }
                   else { Select-MainExe (@($deepFiles | Where-Object { $_.Extension -ieq ".exe" })) }
    $peInfo = if ($mainExeItem) { Get-PeInfo $mainExeItem.FullName } else { [pscustomobject]@{ bitness = "unknown" } }

    if ($luaDll.Count -gt 0 -or $looseLua.Count -gt 0) {
        $evidence = @()
        if ($luaDll.Count -gt 0) { $evidence += $luaDll[0].FullName }
        if ($looseLua.Count -gt 0) { $evidence += $looseLua[0].FullName }
        $luaVer = "未知；请查当前日志、对应引擎参考或精确版本源"
        if ($luaDll.Count -gt 0 -and $luaDll[0].Name -match 'lua5(\d)') { $luaVer = "Lua 5.$($Matches[1]) (from the DLL name; LuaJIT reports itself as 5.1 too)" }
        Add-Match "scripted" "Lua (embedded)" $luaVer $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) $evidence 1
    } elseif ($pythonDll.Count -gt 0 -or $loosePy.Count -gt 0) {
        $evidence = @()
        if ($pythonDll.Count -gt 0) { $evidence += $pythonDll[0].FullName }
        if ($loosePy.Count -gt 0) { $evidence += $loosePy[0].FullName }
        $pyVer = "未知；请查当前日志、对应引擎参考或精确版本源"
        if ($pythonDll.Count -gt 0 -and $pythonDll[0].Name -match 'python3(\d+)') { $pyVer = "Python 3.$($Matches[1]) (from the DLL name)" }
        Add-Match "scripted" "Python (embedded)" $pyVer $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) $evidence 1
    } elseif ($looseSquirrel.Count -gt 0) {
        Add-Match "scripted" "Squirrel (embedded)" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness `
            $(if ($mainExeItem) { $mainExeItem.FullName } else { $null }) @($looseSquirrel[0].FullName) 1
    }
}

# =============================================================================
# 10. other: JVM, HashLink, Adobe AIR (small, named catch-alls)
# =============================================================================
if (-not ($engineMatches | Where-Object { $_.strength -eq 2 })) {
    $javaExe = Get-ExistingDir (Join-P $rootFull @("jre", "bin"))
    $lwjgl = DeepFiles-Like "lwjgl*.dll"
    if ($javaExe -or $lwjgl.Count -gt 0) {
        $evidence = @()
        if ($javaExe) { $evidence += $javaExe }
        if ($lwjgl.Count -gt 0) { $evidence += $lwjgl[0].FullName }
        Add-Match "other" "JVM (bundled Java runtime)" "未知；请查当前日志、对应引擎参考或精确版本源" "unknown" $null $evidence 1
    }
    $libhl = DeepFiles-Like "libhl.dll"
    if ($libhl.Count -gt 0) {
        Add-Match "other" "HashLink" "未知；请查当前日志、对应引擎参考或精确版本源" "unknown" $null @($libhl[0].FullName) 1
    }
    $airFolder = Get-ExistingDir (Join-P $rootFull @("Adobe AIR"))
    if ($airFolder) {
        Add-Match "other" "Adobe AIR" "未知；请查当前日志、对应引擎参考或精确版本源" "unknown" $null @($airFolder) 1
    }
}

# =============================================================================
# 11. native-custom: true last resort, only when nothing else matched at all
# (not even a weak candidate: a weak, named guess beats an unnamed engine).
# =============================================================================
if ($engineMatches.Count -eq 0) {
    $allExeCandidates = @($deepFiles | Where-Object { $_.Extension -ieq ".exe" -and $_.Name -notmatch $MainExeBlocklist })
    $mainExeItem = Select-MainExe $allExeCandidates
    if ($mainExeItem) {
        $peInfo = Get-PeInfo $mainExeItem.FullName
        if (-not $peInfo.isManaged -and -not $peInfo.error) {
            $hints = New-Object System.Collections.Generic.List[string]
            foreach ($n in @("clausewitz", "jomini")) {
                $d = Get-ExistingDir (Join-P $rootFull @($n))
                if ($d) { $hints.Add($d) }
            }
            $evidence = @($mainExeItem.FullName, "未匹配已知签名；PE 中未发现 CLR 目录，仍需核对运行时")
            foreach ($h in $hints) { $evidence += "未分类线索，来源尚未确认：$h" }
            Add-Match "native-custom" "未知原生引擎候选" "未知；请查当前日志、对应引擎参考或精确版本源" $peInfo.bitness $mainExeItem.FullName $evidence 1
        }
    }
}

# --- Pick the best match, everything else becomes a candidate ---------------

$ordered = @($engineMatches | Sort-Object -Property @{Expression = "strength"; Descending = $true }, @{Expression = { $_.evidence.Count }; Descending = $true })

if ($ordered.Count -eq 0) {
    $emptyResult = [pscustomobject]@{
        confirmed  = $false
        scanIncomplete = $scanIncomplete
        family     = "unknown"
        engine     = $null
        version    = $null
        bitness    = "unknown"
        mainExe    = $null
        evidence   = @()
        candidates = @()
    }
    ConvertTo-Json -InputObject $emptyResult -Depth 5
    Write-Diag "未找到已知引擎证据：$rootFull。请继续只读取证，不直接认定自定义原生引擎。"
    exit 1
}

$best = $ordered[0]
$candidates = @($ordered | Select-Object -Skip 1 | ForEach-Object {
    [pscustomobject]@{
        family   = $_.family
        engine   = $_.engine
        version  = $_.version
        evidence = $_.evidence
    }
})

$result = [pscustomobject]@{
    confirmed  = $false
    scanIncomplete = $scanIncomplete
    mainExeSelection = "启发式候选；请核对实际启动进程"
    architecture = $(if ($best.mainExe) { (Get-PeInfo $best.mainExe).machine } else { $null })
    architectureNote = "Machine 不等于 AnyCPU 实际位数；x64 与 ARM64 需分别确认"
    family     = $best.family
    engine     = $best.engine
    version    = $best.version
    bitness    = $best.bitness
    mainExe    = $best.mainExe
    evidence   = $best.evidence
    candidates = $candidates
}

ConvertTo-Json -InputObject $result -Depth 6
exit 0
