#Requires -Version 5.1
[CmdletBinding()]
param([string]$OutputDirectory)
$ErrorActionPreference = 'Stop'
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $PSScriptRoot 'dist' }
Push-Location $PSScriptRoot
$previousIndex = $env:GIT_INDEX_FILE
$releaseIndexPath = $null
try {
    $version = ([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'VERSION'))).Trim()
    if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid VERSION.' }
    $committedVersion = (git show HEAD:VERSION)
    if ($LASTEXITCODE -ne 0 -or $committedVersion.Trim() -ne $version) { throw 'Commit VERSION before building a release.' }
    $dirty = git status --porcelain --untracked-files=no
    if ($LASTEXITCODE -ne 0 -or $dirty) { throw 'Commit tracked changes before building a release.' }
    $output = [IO.Path]::GetFullPath($OutputDirectory)
    [void][IO.Directory]::CreateDirectory($output)
    $packageJson = git show HEAD:release-packages.json
    if ($LASTEXITCODE -ne 0) { throw 'Missing committed package manifest.' }
    $manifest = ConvertFrom-Json -InputObject ($packageJson -join "`n")
    $timestamp = (git show -s --format=%ct HEAD).Trim()
    if ($LASTEXITCODE -ne 0 -or $timestamp -notmatch '^\d+$') { throw 'Cannot determine commit timestamp.' }
    $releaseIndexPath = Join-Path ([IO.Path]::GetTempPath()) ('tct-release-index-' + [guid]::NewGuid().ToString('N'))
    $env:GIT_INDEX_FILE = $releaseIndexPath
    $sums = @()
    foreach ($package in $manifest.packages) {
        if ($package.id -notmatch '^[a-z-]+$' -or $package.format -notin @('zip', 'tar.gz')) { throw 'Invalid package manifest.' }
        git read-tree --empty
        if ($LASTEXITCODE -ne 0) { throw 'Cannot initialize package index.' }
        foreach ($mapping in $package.files.PSObject.Properties) {
            $source = $mapping.Name
            $destination = [string]$mapping.Value
            if ($destination -notmatch '^[a-zA-Z0-9_./-]+$' -or $destination -match '(^/|(^|/)\.\.(/|$))') { throw 'Invalid package destination.' }
            $blob = git rev-parse "HEAD:$source"
            if ($LASTEXITCODE -ne 0) { throw "Missing committed file: $source" }
            git update-index --add --cacheinfo "100644,$($blob.Trim()),$destination"
            if ($LASTEXITCODE -ne 0) { throw "Cannot add $destination to package." }
        }
        $tree = git write-tree
        if ($LASTEXITCODE -ne 0) { throw 'Cannot write package tree.' }
        $name = "terminal-command-tools-$($package.id)-$version"
        $archivePath = Join-Path $output "$name.$($package.format)"
        git -c core.autocrlf=false archive "--format=$($package.format)" "--mtime=@$timestamp" "--prefix=$name/" "--output=$archivePath" $tree.Trim()
        if ($LASTEXITCODE -ne 0) { throw "Cannot archive $name. Requires Git with --mtime support." }
        $hash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()
        $sums += "$hash  $name.$($package.format)"
        Write-Output $archivePath
    }
    $sumsPath = Join-Path $output 'SHA256SUMS.txt'
    [IO.File]::WriteAllText($sumsPath, ($sums -join "`n") + "`n", (New-Object Text.UTF8Encoding($false)))
    Write-Output $sumsPath
} finally {
    $env:GIT_INDEX_FILE = $previousIndex
    if ($releaseIndexPath) {
        foreach ($file in @($releaseIndexPath, "$releaseIndexPath.lock")) {
            if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
        }
    }
    Pop-Location
}
