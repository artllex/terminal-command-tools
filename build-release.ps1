#Requires -Version 5.1
[CmdletBinding()]
param([string]$OutputDirectory)
$ErrorActionPreference = 'Stop'
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $PSScriptRoot 'dist' }
Push-Location $PSScriptRoot
try {
    $version = ([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'VERSION'))).Trim()
    if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid VERSION.' }
    $committedVersion = (git show HEAD:VERSION)
    if ($LASTEXITCODE -ne 0 -or $committedVersion.Trim() -ne $version) { throw 'Commit VERSION before building a release.' }
    $dirty = git status --porcelain --untracked-files=no
    if ($LASTEXITCODE -ne 0 -or $dirty) { throw 'Commit tracked changes before building a release.' }
    $output = [IO.Path]::GetFullPath($OutputDirectory)
    [void][IO.Directory]::CreateDirectory($output)
    $zipPath = Join-Path $output "terminal-command-tools-$version.zip"
    git archive --format=zip "--prefix=terminal-command-tools-$version/" "--output=$zipPath" HEAD
    if ($LASTEXITCODE -ne 0) { throw 'git archive failed.' }
    $hash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $sumsPath = Join-Path $output 'SHA256SUMS.txt'
    [IO.File]::WriteAllText($sumsPath, "$hash  terminal-command-tools-$version.zip`n", (New-Object Text.UTF8Encoding($false)))
    Write-Output $zipPath
    Write-Output $sumsPath
} finally { Pop-Location }
