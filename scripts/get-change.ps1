# get-change.ps1  (Windows PowerShell 5.1+ / PowerShell 7)
# Usage: powershell -ExecutionPolicy Bypass -File get-change.ps1 <repo> <lang> <start> <end>
# Normally called through get-change.bat
#
# Writes a 'changes' file into every version folder of <repo>:
#   A "path/inside/the/version/folder"    added in this version
#   M "path/inside/the/version/folder"    modified (content differs from the previous version)
#   D "path/inside/the/version/folder"    deleted (was in the previous version, gone here)
# Paths use forward slashes and are relative to the version folder.
# scripts/nicadpp reads these files as its change set (CHANGES=auto, the default).
# The versions must be consecutive: r<N>'s 'changes' is against r<N-1>.

param(
    [string]$Repo  = "repo",
    [string]$Lang  = "java",
    [int]$Start    = 0,
    [int]$End      = [int]::MaxValue
)

$map = @{
    java=@('java'); c=@('c','h'); cpp=@('cpp','cc','cxx','hpp','hh','hxx')
    'c++'=@('cpp','cc','cxx','hpp','hh','hxx'); cxx=@('cpp','cc','cxx','hpp','hh','hxx')
    cs=@('cs'); 'c#'=@('cs'); csharp=@('cs'); python=@('py'); py=@('py')
    js=@('js'); javascript=@('js'); ts=@('ts','tsx'); typescript=@('ts','tsx')
    php=@('php'); go=@('go'); rust=@('rs'); rs=@('rs'); kotlin=@('kt','kts'); kt=@('kt','kts')
    swift=@('swift'); ruby=@('rb'); rb=@('rb'); scala=@('scala','sc')
    objc=@('m','mm'); 'objective-c'=@('m','mm'); dart=@('dart')
    perl=@('pl','pm'); pl=@('pl','pm'); lua=@('lua')
}
$key  = $Lang.ToLower()
$exts = if ($map.ContainsKey($key)) { $map[$key] } else { @($key.TrimStart('.')) }

$extSet = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
foreach ($e in $exts) { [void]$extSet.Add(".$e") }

if (-not (Test-Path -LiteralPath $Repo -PathType Container)) { Write-Host "ERROR: '$Repo' does not exist."; exit 1 }
$Repo = (Resolve-Path -LiteralPath $Repo).Path.TrimEnd('\')

# Version folders: any prefix + number, numeric sort, filtered by range
$versions = @()
foreach ($d in (Get-ChildItem -LiteralPath $Repo -Directory)) {
    if ($d.Name -match '^[A-Za-z_.\-]*(\d+)$') {
        $num = [int]$Matches[1]
        if ($num -ge $Start -and $num -le $End) {
            $versions += [pscustomobject]@{ Num = $num; Dir = $d }
        }
    }
}
$versions = @($versions | Sort-Object Num)
if ($versions.Count -eq 0) { Write-Host "ERROR: No version folders in range $Start..$End"; exit 1 }

Write-Host "Repository : $Repo"
Write-Host "Language   : $Lang ($($exts -join ', '))"
Write-Host "Versions   : $($versions.Count)  (range $Start..$End)`n"

$md5 = [System.Security.Cryptography.MD5]::Create()

function Get-SourceFiles([string]$dir) {
    $h = @{}
    $len = $dir.Length + 1
    foreach ($f in [System.IO.Directory]::EnumerateFiles($dir, '*', [System.IO.SearchOption]::AllDirectories)) {
        if ($extSet.Contains([System.IO.Path]::GetExtension($f))) {
            $rel = $f.Substring($len).Replace('\', '/')
            $h[$rel] = [BitConverter]::ToString($md5.ComputeHash([System.IO.File]::ReadAllBytes($f)))
        }
    }
    return $h
}

$enc  = New-Object System.Text.UTF8Encoding($false)
$prev = @{}
$n = 0

foreach ($v in $versions) {
    $n++
    $dir   = $v.Dir.FullName
    $files = Get-SourceFiles $dir

    $dels = New-Object System.Collections.Generic.List[string]
    $adds = New-Object System.Collections.Generic.List[string]
    $mods = New-Object System.Collections.Generic.List[string]

    foreach ($f in $prev.Keys) {
        if ($files.ContainsKey($f)) { if ($files[$f] -ne $prev[$f]) { $mods.Add($f) } }
        else { $dels.Add($f) }
    }
    foreach ($f in $files.Keys) { if (-not $prev.ContainsKey($f)) { $adds.Add($f) } }

    $dels.Sort([StringComparer]::Ordinal); $adds.Sort([StringComparer]::Ordinal); $mods.Sort([StringComparer]::Ordinal)

    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($f in $dels) { $lines.Add("D `"$f`"") }
    foreach ($f in $adds) { $lines.Add("A `"$f`"") }
    foreach ($f in $mods) { $lines.Add("M `"$f`"") }

    [System.IO.File]::WriteAllLines((Join-Path $dir 'changes'), $lines, $enc)
    Write-Host ("[{0}/{1}] {2,-16} A:{3,-6} M:{4,-6} D:{5,-6}" -f $n, $versions.Count, $v.Dir.Name, $adds.Count, $mods.Count, $dels.Count)
    $prev = $files
}

Write-Host "`nDONE. 'changes' created in $($versions.Count) folders."
