#Requires -Version 5.1
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$installer = Join-Path $PSScriptRoot 'install-windows.ps1'
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('terminal-marks-test-' + [guid]::NewGuid().ToString('N'))
$originalLocalAppData = $env:LOCALAPPDATA
[void][IO.Directory]::CreateDirectory($testRoot)
function Assert($Condition, $Message) { if (-not $Condition) { throw "FAIL: $Message" } }
function Save-Fixture($Name, $Content) {
    $path = Join-Path $testRoot $Name
    [IO.File]::WriteAllText($path, $Content, (New-Object Text.UTF8Encoding($false)))
    return $path
}
try {
    foreach ($layout in @('legacy', 'modern')) {
        $extra = ''
        if ($layout -eq 'modern') { $extra = '"keybindings": [{"id":"Terminal.CopyToClipboard","keys":"ctrl+c"}],' }
        $fixture = @'
{
  // Comment supported by Windows Terminal
  "actions": [{"command":"copy", "keys":["alt+c","f11","ctrl+,","ctrl+["]}],
  "profiles": {"defaults":{"autoMarkPrompts":false,"font":{"face":"Cascadia Code"}},"list":[{"name":"Keep me"}]},
  "testUrl":"https://example.org/a//b/*text*/",
  "testEscapes":"quoted: \"value\"; path: C:\\folder\\",
  "schemes":[{"name":"my scheme"},],
  REPLACE_EXTRA
}
'@
        $path = Save-Fixture "$layout.json" ($fixture.Replace('REPLACE_EXTRA', $extra))
        & $installer -SettingsPath $path
        $installed = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
        Assert ($installed.testUrl -eq 'https://example.org/a//b/*text*/') 'JSONC parser preserves URLs and comment-like strings'
        Assert ($installed.profiles.defaults.font.face -eq 'Cascadia Code') 'font retained'
        Assert ($installed.actions.Count -eq 3) 'two actions added'
        Assert ($installed.profiles.defaults.autoMarkPrompts -eq $true) 'marks enabled'
        if ($layout -eq 'modern') { Assert ($installed.keybindings.Count -eq 3) 'modern bindings added' }
        else { Assert ($installed.actions[1].keys -eq 'ctrl+shift+i') 'legacy binding added' }
        $hash = (Get-FileHash -LiteralPath $path).Hash
        & $installer -SettingsPath $path
        & $installer -SettingsPath $path -Mode Check
        Assert ((Get-FileHash -LiteralPath $path).Hash -eq $hash) 'repeat install/check leave file byte-identical'
        # Add a user setting after installation; uninstall must retain it.
        $installed | Add-Member NoteProperty userChange 'keep this'
        [IO.File]::WriteAllText($path, (ConvertTo-Json $installed -Depth 100))
        & $installer -SettingsPath $path -Mode Uninstall
        $restored = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
        Assert ($restored.actions.Count -eq 1) 'pre-existing action retained'
        Assert ($restored.userChange -eq 'keep this') 'later user setting retained'
        Assert ($restored.profiles.defaults.autoMarkPrompts -eq $false) 'previous false value restored'
        Assert ($null -eq $restored.profiles.defaults.PSObject.Properties['showMarksOnScrollbar']) 'absent flag removed'
        Assert (-not (Test-Path -LiteralPath "$path.terminal-command-marks.state.json")) 'ownership ledger removed'
        Write-Host "PASS: $layout install, repeat, check, selective uninstall"
    }
    $path = Save-Fixture 'empty.json' '{}'
    & $installer -SettingsPath $path
    & $installer -SettingsPath $path -Mode Uninstall
    Assert ((Get-Content $path -Raw | ConvertFrom-Json).PSObject.Properties.Name.Count -eq 0) 'created containers removed'
    $path = Save-Fixture 'conflict.json' '{"actions":[{"command":"paste","keys":"shift+ctrl+i"}]}'
    $hash = (Get-FileHash $path).Hash
    $failed = $false
    try { & $installer -SettingsPath $path } catch { $failed = $true }
    Assert $failed 'conflict rejected even with reordered modifiers'
    Assert ((Get-FileHash $path).Hash -eq $hash) 'conflict does not change settings'
    & $installer -SettingsPath $path -CommandKey 'ctrl+alt+i'
    & $installer -SettingsPath $path -Mode Check -CommandKey 'ctrl+alt+i'
    & $installer -SettingsPath $path -Mode Uninstall
    Write-Host 'PASS: empty settings, conflict rejection and alternative shortcut'
    $path = Save-Fixture 'existing.json' '{"actions":[{"id":"User.Existing.Command","command":{"action":"selectCommand","direction":"prev"}},{"id":"User.Existing.Output","command":{"action":"selectOutput","direction":"prev"}}],"keybindings":[{"id":"User.Existing.Command","keys":"ctrl+shift+i"},{"id":"User.Existing.Output","keys":"ctrl+shift+o"}],"profiles":{"defaults":{"autoMarkPrompts":true,"showMarksOnScrollbar":true}}}'
    $hash = (Get-FileHash $path).Hash
    & $installer -SettingsPath $path
    & $installer -SettingsPath $path -Mode Check
    & $installer -SettingsPath $path -Mode Uninstall
    Assert ((Get-FileHash $path).Hash -eq $hash) 'existing equivalent shortcuts are not claimed or changed'
    $path = Save-Fixture 'broken.json' '{"not valid":'
    $hash = (Get-FileHash $path).Hash
    $failed = $false
    try { & $installer -SettingsPath $path } catch { $failed = $true }
    Assert $failed 'malformed JSON rejected'
    Assert ((Get-FileHash $path).Hash -eq $hash) 'malformed JSON untouched'
    Write-Host 'PASS: existing shortcuts and malformed JSON'
    $path = Save-Fixture 'modified.json' '{}'
    & $installer -SettingsPath $path
    $modified = Get-Content $path -Raw | ConvertFrom-Json
    $modified.actions[0].keys = 'ctrl+alt+j'
    $modified.profiles.defaults.autoMarkPrompts = $false
    [IO.File]::WriteAllText($path, (ConvertTo-Json $modified -Depth 100))
    & $installer -SettingsPath $path -Mode Uninstall
    $modified = Get-Content $path -Raw | ConvertFrom-Json
    Assert ($modified.actions.Count -eq 1 -and $modified.actions[0].keys -eq 'ctrl+alt+j') 'edited managed binding retained'
    Assert ($modified.profiles.defaults.autoMarkPrompts -eq $false) 'edited flag retained'
    Write-Host 'PASS: user edits to managed entries retained'
    $path = Save-Fixture 'single-modifier.json' '{}'
    & $installer -SettingsPath $path -CommandKey ctrl+i -OutputKey ctrl+o
    $single = Get-Content $path -Raw | ConvertFrom-Json
    Assert ($single.actions[0].keys -eq 'ctrl+i') 'single modifier shortcut normalized correctly'
    & $installer -SettingsPath $path -Mode Uninstall
    Write-Host 'PASS: single-modifier shortcuts'
    # Redirect discovery to our own fixtures, never the actual user's settings.
    $env:LOCALAPPDATA = Join-Path $testRoot 'fake-localappdata'
    $stable = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
    $preview = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json'
    $unpackaged = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json'
    foreach ($file in @($stable, $preview, $unpackaged)) {
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $file))
        [IO.File]::WriteAllText($file, '{}')
    }
    $failed = $false
    try { & $installer } catch { $failed = $true }
    Assert $failed 'ambiguous discovery rejected'
    & $installer -Channel Stable
    Assert ([IO.File]::ReadAllText($preview) -eq '{}') 'explicit channel leaves Preview unchanged'
    & $installer -Channel All
    & $installer -Channel All -Mode Check
    & $installer -Channel All -Mode Uninstall
    $env:LOCALAPPDATA = $originalLocalAppData
    Write-Host 'PASS: channel discovery, ambiguity, specific channel and All'
    Write-Host 'All Windows installer tests passed. Real Terminal keyboard behaviour requires a UI check.'
} finally {
    $env:LOCALAPPDATA = $originalLocalAppData
    # Verify the exact generated temporary root before enumerating cleanup paths.
    $resolvedTestRoot = [IO.Path]::GetFullPath($testRoot)
    $tempParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\') + '\'
    if (-not $resolvedTestRoot.StartsWith($tempParent, [StringComparison]::OrdinalIgnoreCase) -or (Split-Path $resolvedTestRoot -Leaf) -notlike 'terminal-marks-test-*') { throw 'Unsafe test cleanup path.' }
    Get-ChildItem -LiteralPath $testRoot -Recurse -File | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
    Get-ChildItem -LiteralPath $testRoot -Recurse -Directory | Sort-Object FullName -Descending | ForEach-Object { Remove-Item -LiteralPath $_.FullName }
    Remove-Item -LiteralPath $testRoot
}
