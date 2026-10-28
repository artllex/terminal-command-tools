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
    foreach ($previousValue in @('absent', 'true', 'false')) {
        $override = if ($previousValue -eq 'absent') { '' } else { ',"autoMarkPrompts":' + $previousValue }
        $path = Save-Fixture "bash-$previousValue.json" ('{"profiles":{"defaults":{"autoMarkPrompts":true},"list":[{"guid":"{bash}","name":"Remote Bash"' + $override + '},{"guid":"{pwsh}","name":"PowerShell","autoMarkPrompts":true}]}}')
        & $installer -SettingsPath $path -BashProfile 'Remote Bash'
        $installed = Get-Content $path -Raw | ConvertFrom-Json
        Assert ($installed.profiles.list[0].autoMarkPrompts -ceq $false) 'Bash profile disables Enter heuristic'
        Assert ($installed.profiles.defaults.autoMarkPrompts -ceq $true) 'global defaults retained'
        Assert ($installed.profiles.list[1].autoMarkPrompts -ceq $true) 'other profile retained'
        $hash = (Get-FileHash $path).Hash
        & $installer -SettingsPath $path -BashProfile '{bash}'
        & $installer -SettingsPath $path -Mode Check
        Assert ((Get-FileHash $path).Hash -eq $hash) 'Bash profile repeat/check are idempotent'
        & $installer -SettingsPath $path -Mode Uninstall
        $restored = Get-Content $path -Raw | ConvertFrom-Json
        if ($previousValue -eq 'absent') {
            Assert ($null -eq $restored.profiles.list[0].PSObject.Properties['autoMarkPrompts']) 'inherited value restored'
        } else {
            Assert ($restored.profiles.list[0].autoMarkPrompts -eq ($previousValue -eq 'true')) 'explicit profile value restored'
        }
    }
    $path = Save-Fixture 'upgrade.json' '{"profiles":{"list":[{"guid":"{bash}","name":"Remote Bash"}]}}'
    & $installer -SettingsPath $path
    # Simulate a v1.2.0 ledger with no per-profile extension.
    $ledgerPath = "$path.terminal-command-marks.state.json"
    $ledger = Get-Content $ledgerPath -Raw | ConvertFrom-Json
    $ledger.PSObject.Properties.Remove('profileFlags')
    [IO.File]::WriteAllText($ledgerPath, (ConvertTo-Json $ledger -Depth 100))
    & $installer -SettingsPath $path -BashProfile 'Remote Bash'
    $upgraded = Get-Content $ledgerPath -Raw | ConvertFrom-Json
    Assert ($upgraded.entries.Count -eq 2) 'upgrade retains ownership of original shortcuts'
    Assert ($upgraded.flags.Count -eq 2) 'upgrade retains original default values'
    & $installer -SettingsPath $path -Mode Check
    $changed = Get-Content $path -Raw | ConvertFrom-Json
    $changed.profiles.list[0].autoMarkPrompts = $true
    [IO.File]::WriteAllText($path, (ConvertTo-Json $changed -Depth 100))
    $failed = $false
    try { & $installer -SettingsPath $path -Mode Check } catch { $failed = $true }
    Assert $failed 'Check detects edited managed Bash profile'
    & $installer -SettingsPath $path -Mode Uninstall
    $restored = Get-Content $path -Raw | ConvertFrom-Json
    Assert ($restored.profiles.list[0].autoMarkPrompts -ceq $true) 'uninstall preserves later user edit'
    Assert ($null -eq $restored.PSObject.Properties['actions']) 'upgraded shortcut ownership preserved for uninstall'
    foreach ($names in @(@('Missing'), @('Duplicate'))) {
        $path = Save-Fixture ('invalid-profile-' + $names[0] + '.json') '{"profiles":{"list":[{"name":"Duplicate"},{"name":"Duplicate"}]}}'
        $hash = (Get-FileHash $path).Hash
        $failed = $false
        try { & $installer -SettingsPath $path -BashProfile $names[0] } catch { $failed = $true }
        Assert $failed 'missing or ambiguous profile rejected'
        Assert ((Get-FileHash $path).Hash -eq $hash) 'invalid profile leaves settings unchanged'
        Assert (-not (Test-Path "$path.terminal-command-marks.state.json")) 'invalid profile leaves no ledger'
    }
    Write-Host 'PASS: Bash profile overrides, upgrade from old ledger, user edits and profile validation'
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
