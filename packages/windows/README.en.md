# Terminal Command Tools — Windows

[Polski](README.md) · [MIT](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/LICENSE)

This package configures Windows Terminal shortcuts for the current Windows user. It does not include the Bash or Ubuntu Desktop installers.

## Install

Extract the ZIP and double-click **install-windows.cmd**. Administrator privileges are not needed. Windows Terminal must already be installed and have been started at least once.

Alternatively, from the package directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-windows.ps1
```

- **Ctrl+Shift+I** — select previous command.
- **Ctrl+Shift+O** — select previous output.

The installer also enables prompt markers and scrollbar marks. Other settings are preserved and a backup is created before changes. Equivalent shortcuts are reused; explicit conflicts stop changes to that settings file.

## Channels and alternative keys

```powershell
.\install-windows.cmd -Channel Stable
.\install-windows.cmd -Channel Preview
.\install-windows.cmd -SettingsPath "D:\Terminal\settings\settings.json"
.\install-windows.cmd -CommandKey ctrl+alt+i -OutputKey ctrl+alt+o
```

Detection supports Stable, Preview and Unpackaged. Choose a channel when multiple installations are found. `-Channel All` processes them sequentially; failure does not roll back earlier configurations.

## Check, test and uninstall

```powershell
.\install-windows.cmd -Mode Check
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\verify-windows.ps1
.\install-windows.cmd -Mode Uninstall
```

Repeat the same channel/path parameters for checking and removal; repeat custom keys when checking. Tests use temporary files. Uninstallation preserves pre-existing bindings and later edits. Keep `settings.json.terminal-command-marks.state.json` for removal. Backups are named `settings.json.terminal-command-marks.<id>.bak`.

Requires Windows PowerShell 5.1 or PowerShell 7 and Windows Terminal 1.21+. Modified JSON is reserialized, so comments and original formatting remain only in the backup. `ExecutionPolicy Bypass` applies only to that process.

## Windows → SSH → Linux

The Linux server needs the separate [Bash package](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-bash-1.2.0.tar.gz). Install it there and reconnect SSH. The Windows installer does not add markers to the local PowerShell profile.

Use a dedicated Terminal profile that directly starts `ssh user@server`. With the current repository source (not yet in the v1.2.0 package), apply the fix by specifying the existing profile name or GUID:

```powershell
.\install-windows.cmd -BashProfile "cloud"
.\install-windows.cmd -Mode Check -BashProfile "cloud"
```

This sets `autoMarkPrompts=false` only in that profile, preventing the Enter heuristic from classifying the echoed SSH command as output before Bash's own marker. Other profiles retain their settings. Existing installations can be updated without uninstalling. `Check` remembers managed profiles; `Uninstall` restores earlier values while preserving later user edits. Starting SSH inside a regular PowerShell profile still uses that regular profile's settings.

Open a new tab with this profile and run `printf 'FIRST LINE\nSECOND LINE\n'`. After the prompt returns, **Esc → Ctrl+Shift+O** should select both output lines; **Esc → Ctrl+Shift+I** should select only the command. Existing text markers are not repaired retroactively.

[Full English guide](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/README.en.md) · [Release and SHA256SUMS.txt](https://github.com/Artllex/terminal-command-tools/releases/tag/v1.2.0)
