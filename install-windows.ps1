#Requires -Version 5.1
<#
Installs Windows Terminal shortcuts for the current Windows user.
Does not install Windows Terminal or modify PowerShell/Bash profiles.
#>
[CmdletBinding()]
param(
    [ValidateSet('Install', 'Check', 'Uninstall')][string]$Mode = 'Install',
    [string]$SettingsPath,
    [ValidateSet('Auto', 'Stable', 'Preview', 'Unpackaged', 'All')][string]$Channel = 'Auto',
    [string]$CommandKey = 'ctrl+shift+i',
    [string]$OutputKey = 'ctrl+shift+o',
    [string[]]$BashProfile = @()
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

function Get-Property($Object, [string]$Name) {
    if ($null -ne $Object -and $null -ne $Object.PSObject.Properties[$Name]) {
        return $Object.PSObject.Properties[$Name].Value
    }
    return $null
}
function Set-Property($Object, [string]$Name, $Value) {
    $Object | Add-Member -MemberType NoteProperty -Name $Name -Value $Value -Force
}
function ConvertFrom-Jsonc([string]$Text) {
    # Remove comments without touching quoted URLs, escapes or comment-like text.
    $clean = New-Object System.Text.StringBuilder
    $quoted = $false
    $escaped = $false
    for ($i = 0; $i -lt $Text.Length; $i++) {
        $ch = $Text[$i]
        if ($quoted) {
            [void]$clean.Append($ch)
            if ($escaped) { $escaped = $false }
            elseif ($ch -eq '\') { $escaped = $true }
            elseif ($ch -eq '"') { $quoted = $false }
        } elseif ($ch -eq '"') {
            $quoted = $true
            [void]$clean.Append($ch)
        } elseif ($ch -eq '/' -and $i + 1 -lt $Text.Length -and $Text[$i + 1] -eq '/') {
            while ($i -lt $Text.Length -and $Text[$i] -ne "`n") { $i++ }
            [void]$clean.Append("`n")
        } elseif ($ch -eq '/' -and $i + 1 -lt $Text.Length -and $Text[$i + 1] -eq '*') {
            $i += 2
            while ($i + 1 -lt $Text.Length -and -not ($Text[$i] -eq '*' -and $Text[$i + 1] -eq '/')) { $i++ }
            if ($i + 1 -ge $Text.Length) { throw 'Unterminated JSON comment.' }
            $i++
            [void]$clean.Append(' ')
        } else { [void]$clean.Append($ch) }
    }
    if ($quoted) { throw 'Unterminated JSON string.' }
    $textWithoutComments = $clean.ToString()
    $clean = New-Object System.Text.StringBuilder
    $quoted = $false
    $escaped = $false
    for ($i = 0; $i -lt $textWithoutComments.Length; $i++) {
        $ch = $textWithoutComments[$i]
        if ($quoted) {
            [void]$clean.Append($ch)
            if ($escaped) { $escaped = $false }
            elseif ($ch -eq '\') { $escaped = $true }
            elseif ($ch -eq '"') { $quoted = $false }
        } elseif ($ch -eq '"') {
            $quoted = $true
            [void]$clean.Append($ch)
        } elseif ($ch -eq ',') {
            $next = $i + 1
            while ($next -lt $textWithoutComments.Length -and [char]::IsWhiteSpace($textWithoutComments[$next])) { $next++ }
            if ($next -ge $textWithoutComments.Length -or $textWithoutComments[$next] -notin @('}', ']')) { [void]$clean.Append($ch) }
        } else { [void]$clean.Append($ch) }
    }
    $result = ConvertFrom-Json -InputObject $clean.ToString()
    if ($null -eq $result -or $result -isnot [pscustomobject]) { throw 'Settings must contain a JSON object.' }
    return $result
}
function Get-Json($Object) { return ConvertTo-Json -InputObject $Object -Depth 100 -Compress }
function Get-Key([string]$Key) {
    $parts = @($Key.ToLowerInvariant().Replace(' ', '').Split('+'))
    if ($parts.Count -eq 0 -or $parts[-1] -notmatch '^(?:[a-z0-9_-]+|[,./;''\[\]\\`=])$') { throw "Invalid shortcut: $Key" }
    $mods = @()
    if ($parts.Count -gt 1) { $mods = @($parts[0..($parts.Count - 2)]) }
    foreach ($mod in $mods) { if ($mod -notin @('ctrl', 'alt', 'shift', 'win')) { throw "Invalid modifier in $Key" } }
    if (@($mods | Select-Object -Unique).Count -ne $mods.Count) { throw "Repeated modifier in $Key" }
    return (@(@('ctrl', 'alt', 'shift', 'win') | Where-Object { $_ -in $mods }) + $parts[-1]) -join '+'
}
function Test-Selection($Settings, $Binding, [string]$Action) {
    $command = Get-Property $Binding 'command'
    if ($null -eq $command) {
        $id = Get-Property $Binding 'id'
        $definition = @(Get-Property $Settings 'actions' | Where-Object { (Get-Property $_ 'id') -eq $id })
        if ($definition.Count -eq 1) { $command = Get-Property $definition[0] 'command' }
    }
    return ((Get-Property $command 'action') -eq $Action -and (Get-Property $command 'direction') -eq 'prev')
}
function Test-Shortcut($Settings, [string]$Key, [string]$Action) {
    $matches = @()
    foreach ($collection in @('actions', 'keybindings')) {
        foreach ($entry in @(Get-Property $Settings $collection)) {
            if ($null -eq $entry) { continue }
            foreach ($entryKey in @(Get-Property $entry 'keys')) {
                if ($null -eq $entryKey) { continue }
                # Unknown pre-existing keys must not block unrelated additions.
                try { $normalized = Get-Key $entryKey }
                catch { $normalized = ([string]$entryKey).ToLowerInvariant().Replace(' ', '') }
                if ($normalized -eq $Key) { $matches += $entry }
            }
        }
    }
    foreach ($entry in $matches) {
        if (-not (Test-Selection $Settings $entry $Action)) {
            throw "Shortcut $Key is already assigned to another action. Choose -CommandKey/-OutputKey. No overwrite was performed."
        }
    }
    return $matches.Count -gt 0
}
function Write-Settings([string]$Path, [string]$Original, $Settings) {
    if ([IO.File]::ReadAllText($Path) -cne $Original) { throw 'Settings changed while the installer was running. Retry after closing the settings editor.' }
    $json = (ConvertTo-Json -InputObject $Settings -Depth 100) + "`r`n"
    $null = ConvertFrom-Jsonc $json
    $suffix = [guid]::NewGuid().ToString('N')
    $temporary = "$Path.$suffix.tmp"
    $backup = "$Path.terminal-command-marks.$suffix.bak"
    try {
        [IO.File]::WriteAllText($temporary, $json, (New-Object Text.UTF8Encoding($false)))
        [IO.File]::Replace($temporary, $Path, $backup)
    } finally { if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary } }
    Write-Host "Backup: $backup"
}
function Find-Profile($Settings, [string]$Identity) {
    if ([string]::IsNullOrWhiteSpace($Identity)) { throw 'Bash profile name or GUID must not be empty.' }
    $profiles = Get-Property (Get-Property $Settings 'profiles') 'list'
    $found = @($profiles | Where-Object {
        (Get-Property $_ 'guid') -eq $Identity -or (Get-Property $_ 'name') -eq $Identity
    })
    if ($found.Count -ne 1) { throw "Profile '$Identity' must match exactly one existing profile name or GUID." }
    return $found[0]
}
function Invoke-Settings([string]$Path) {
    $Path = (Resolve-Path -LiteralPath $Path).ProviderPath
    $statePath = "$Path.terminal-command-marks.state.json"
    $original = [IO.File]::ReadAllText($Path)
    $settings = ConvertFrom-Jsonc $original
    foreach ($collection in @('actions', 'keybindings')) {
        $property = $settings.PSObject.Properties[$collection]
        if ($null -ne $property -and $property.Value -isnot [array]) { throw "Settings $collection must be an array." }
    }
    $state = $null
    $previousStateText = $null
    if (Test-Path -LiteralPath $statePath) {
        $previousStateText = [IO.File]::ReadAllText($statePath)
        $state = ConvertFrom-Json -InputObject $previousStateText
        if ((Get-Property $state 'version') -ne 1) { throw "Unknown installer state: $statePath" }
    }
    if ($Mode -eq 'Uninstall') {
        if ($null -eq $state) { Write-Host "No managed installation: $Path"; return }
        foreach ($added in $state.entries) {
            $collection = $added.collection
            $before = @(Get-Property $settings $collection)
            $remaining = @($before | Where-Object { (Get-Json $_) -cne (Get-Json $added.entry) })
            if ($remaining.Count -eq $before.Count) { Write-Warning "Modified or missing managed entry left unchanged: $collection" }
            Set-Property $settings $collection $remaining
        }
        $profiles = Get-Property $settings 'profiles'
        $defaults = Get-Property $profiles 'defaults'
        foreach ($flag in $state.flags) {
            if ($null -ne $defaults -and (Get-Property $defaults $flag.name) -ceq $true) {
                if ($flag.existed) { Set-Property $defaults $flag.name $flag.previous }
                else { $defaults.PSObject.Properties.Remove($flag.name) }
            } else { Write-Warning "Changed setting left unchanged: $($flag.name)" }
        }
        foreach ($flag in @(Get-Property $state 'profileFlags')) {
            if ($null -eq $flag) { continue }
            try { $profile = Find-Profile $settings $flag.identity }
            catch { Write-Warning "Missing or ambiguous profile left unchanged: $($flag.identity)"; continue }
            if ((Get-Property $profile 'autoMarkPrompts') -ceq $false) {
                if ($flag.existed) { Set-Property $profile 'autoMarkPrompts' $flag.previous }
                else { $profile.PSObject.Properties.Remove('autoMarkPrompts') }
            } else { Write-Warning "Changed profile setting left unchanged: $($flag.identity)" }
        }
        foreach ($collection in $state.createdCollections) {
            if (@(Get-Property $settings $collection).Count -eq 0) { $settings.PSObject.Properties.Remove($collection) }
        }
        if ($state.createdDefaults -and $null -ne $defaults -and @($defaults.PSObject.Properties).Count -eq 0) { $profiles.PSObject.Properties.Remove('defaults') }
        if ($state.createdProfiles -and $null -ne $profiles -and @($profiles.PSObject.Properties).Count -eq 0) { $settings.PSObject.Properties.Remove('profiles') }
        Write-Settings $Path $original $settings
        Remove-Item -LiteralPath $statePath
        Write-Host "Uninstalled: $Path (pre-existing shortcuts retained)."
        return
    }
    $desired = @(
        @{ key = $CommandKey; action = 'selectCommand'; id = 'User.TerminalCommandTools.SelectPreviousCommand' },
        @{ key = $OutputKey; action = 'selectOutput'; id = 'User.TerminalCommandTools.SelectPreviousOutput' }
    )
    $entries = @()
    $createdCollections = @()
    foreach ($item in $desired) {
        $exists = Test-Shortcut $settings $item.key $item.action
        if ($exists) { continue }
        if ($Mode -eq 'Check' -or $null -ne $state) { throw "Missing shortcut $($item.key). Uninstall before repairing a managed installation." }
        foreach ($entry in @(Get-Property $settings 'actions')) {
            if ((Get-Property $entry 'id') -eq $item.id) { throw "Action ID already exists: $($item.id)" }
        }
        $definition = [pscustomobject]@{ command = [pscustomobject]@{ action = $item.action; direction = 'prev' }; id = $item.id }
        $usesSeparateBindings = $null -ne $settings.PSObject.Properties['keybindings']
        if (-not $usesSeparateBindings) { Set-Property $definition 'keys' $item.key }
        if ($null -eq $settings.PSObject.Properties['actions']) { $createdCollections += 'actions'; Set-Property $settings 'actions' @() }
        Set-Property $settings 'actions' (@(Get-Property $settings 'actions') + $definition)
        $entries += [pscustomobject]@{ collection = 'actions'; entry = $definition }
        if ($usesSeparateBindings) {
            $binding = [pscustomobject]@{ id = $item.id; keys = $item.key }
            Set-Property $settings 'keybindings' (@(Get-Property $settings 'keybindings') + $binding)
            $entries += [pscustomobject]@{ collection = 'keybindings'; entry = $binding }
        }
    }
    $profiles = Get-Property $settings 'profiles'
    if ($null -ne $profiles -and $profiles -isnot [pscustomobject]) { throw 'Unsupported profiles format. Requires Windows Terminal 1.21+.' }
    $createdProfiles = $null -eq $profiles
    if ($createdProfiles) { $profiles = [pscustomobject]@{}; Set-Property $settings 'profiles' $profiles }
    $defaults = Get-Property $profiles 'defaults'
    $createdDefaults = $null -eq $defaults
    if ($createdDefaults) { $defaults = [pscustomobject]@{}; Set-Property $profiles 'defaults' $defaults }
    if ($defaults -isnot [pscustomobject]) { throw 'Invalid profiles.defaults object.' }
    $flags = @()
    foreach ($name in @('autoMarkPrompts', 'showMarksOnScrollbar')) {
        if ((Get-Property $defaults $name) -ceq $true) { continue }
        if ($Mode -eq 'Check' -or $null -ne $state) { throw "Setting $name is not enabled. Uninstall before repairing a managed installation." }
        $flags += [pscustomobject]@{ name = $name; existed = $null -ne $defaults.PSObject.Properties[$name]; previous = (Get-Property $defaults $name) }
        Set-Property $defaults $name $true
    }
    $profileFlags = @(@(Get-Property $state 'profileFlags') | Where-Object { $null -ne $_ })
    $newProfileFlags = @()
    $requestedProfiles = @($BashProfile)
    # Check also validates previously managed Bash profiles without requiring
    # callers to remember the profile arguments from the original installation.
    foreach ($flag in $profileFlags) { $requestedProfiles += $flag.identity }
    foreach ($identity in @($requestedProfiles | Select-Object -Unique)) {
        $profile = Find-Profile $settings $identity
        $stableIdentity = Get-Property $profile 'guid'
        if (-not $stableIdentity) { $stableIdentity = Get-Property $profile 'name' }
        if ((Get-Property $profile 'autoMarkPrompts') -ceq $false) { continue }
        if ($Mode -eq 'Check') { throw "Bash profile '$identity' needs autoMarkPrompts=false. Run Install -BashProfile '$identity'." }
        if (@($profileFlags | Where-Object identity -EQ $stableIdentity).Count -gt 0) {
            throw "Managed Bash profile '$identity' was changed. Restore autoMarkPrompts=false or uninstall before reconfiguring."
        }
        $newProfileFlags += [pscustomobject]@{
            identity = $stableIdentity
            existed = $null -ne $profile.PSObject.Properties['autoMarkPrompts']
            previous = Get-Property $profile 'autoMarkPrompts'
        }
        Set-Property $profile 'autoMarkPrompts' $false
    }
    if ($Mode -eq 'Check' -or ($entries.Count -eq 0 -and $flags.Count -eq 0 -and $newProfileFlags.Count -eq 0)) {
        Write-Host "Configured: $Path"; return
    }
    if ($null -ne $state) {
        $manifest = $state
        Set-Property $manifest 'profileFlags' @($profileFlags + $newProfileFlags)
    } else {
        $manifest = [pscustomobject]@{ version = 1; commandKey = $CommandKey; outputKey = $OutputKey; entries = @($entries); flags = @($flags); profileFlags = @($newProfileFlags); createdProfiles = $createdProfiles; createdDefaults = $createdDefaults; createdCollections = @($createdCollections | Select-Object -Unique) }
    }
    # Save ownership before replacing settings; roll back the ledger on failure.
    [IO.File]::WriteAllText($statePath, (ConvertTo-Json -InputObject $manifest -Depth 100), (New-Object Text.UTF8Encoding($false)))
    try { Write-Settings $Path $original $settings }
    catch {
        if ($null -eq $state) { Remove-Item -LiteralPath $statePath }
        else { [IO.File]::WriteAllText($statePath, $previousStateText, (New-Object Text.UTF8Encoding($false))) }
        throw
    }
    Write-Host "Installed: $Path"
}

$CommandKey = Get-Key $CommandKey
$OutputKey = Get-Key $OutputKey
if ($CommandKey -eq $OutputKey) { throw 'Command and output shortcuts must be different.' }
if ($SettingsPath) {
    $paths = @($SettingsPath)
} else {
    $candidates = @(
        @{ channel = 'Stable'; path = (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json') },
        @{ channel = 'Preview'; path = (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json') },
        @{ channel = 'Unpackaged'; path = (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json') }
    )
    $found = @($candidates | Where-Object { (Test-Path -LiteralPath $_.path -PathType Leaf) -and ($Channel -in @('Auto', 'All') -or $_.channel -eq $Channel) })
    if ($found.Count -eq 0) { throw 'No settings.json found. Open Windows Terminal once, or provide -SettingsPath for a portable installation.' }
    if ($Channel -eq 'Auto' -and $found.Count -gt 1) { throw 'Multiple Windows Terminal installations found. Choose -Channel Stable/Preview/Unpackaged/All or -SettingsPath.' }
    $paths = @($found | ForEach-Object { $_.path })
}
foreach ($path in $paths) { Invoke-Settings $path }
Write-Host "Shortcuts: $CommandKey = previous command; $OutputKey = previous output."
Write-Host 'For SSH, install install.sh on the remote Bash server as well.'
