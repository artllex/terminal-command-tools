# Terminal Command Tools

[English](README.en.md) | [Polski](README.md) · License: [MIT](LICENSE)

**Releases:** [latest release — three packages](https://github.com/Artllex/terminal-command-tools/releases/latest) · [changelog](CHANGELOG.md).

Select individual commands and their output in Windows Terminal or the dedicated Ubuntu/WezTerm launcher, including inside SSH sessions. Install system-wide Bash integration on the machine running the shell, and configure the appropriate terminal client with the Windows or Ubuntu desktop installer.

## Choose your download — v1.2.0

| Package | Download | Where to use it |
| --- | --- | --- |
| Windows | [Windows ZIP](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-windows-1.2.0.zip) | Each Windows computer: Terminal shortcut installer. |
| Bash | [Bash tar.gz](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-bash-1.2.0.tar.gz) | Linux server: Bash integration without a graphical terminal. |
| Ubuntu Desktop | [Ubuntu Desktop tar.gz](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-ubuntu-desktop-1.2.0.tar.gz) | Ubuntu desktop computer: WezTerm launcher plus Bash integration. |

**Windows → SSH → Ubuntu:** Windows package on the computer, Bash package on the server. **Ubuntu desktop:** only Ubuntu Desktop is needed on that computer. Extract tar.gz archives with `tar -xzf package-name.tar.gz` and enter the created directory. On Windows, use “Extract All” for the ZIP.

[Download SHA256SUMS.txt](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/SHA256SUMS.txt) — checksums for all three packages. On Linux, `--ignore-missing` checks only archives you downloaded.

## 1. Download on the Linux server

```bash
git clone https://github.com/Artllex/terminal-command-tools.git
cd terminal-command-tools
```

This repository is private. Cloning requires repository access and GitHub authentication. For Git over HTTPS, use a credential manager or token rather than your GitHub account password. Do not put a token into a command URL.

Alternatively, download the **Bash** package from the table above and transfer it to the server. Extract it with `tar -xzf terminal-command-tools-bash-1.2.0.tar.gz` and enter `terminal-command-tools-bash-1.2.0`. It includes the installer, tests and focused English/Polish instructions. Installation does not require Git. For an Ubuntu desktop, choose Ubuntu Desktop instead; it already includes Bash integration.

## 2. Install Bash integration on the server

```bash
sudo bash install.sh
```

Enter the server administrator password when prompted. The installer prints a backup directory and `Installed for all users`.

**Disconnect and reconnect SSH** to activate the integration. No server restart is required. Existing shells and output printed before activation do not receive markers retroactively.

The integration covers all users whose interactive Bash sessions read the normal system startup files. Their prompt text and colours are preserved.

## Shortcuts on the Ubuntu desktop

The default **GNOME Terminal** does not expose Windows Terminal's previous-command/output selection actions. Assigning keys through `gsettings` cannot add that capability. The Ubuntu installer therefore creates a separate **Terminal Command Tools (WezTerm)** application, leaving the default terminal and its settings unchanged.

On the Ubuntu desktop computer, run from the extracted package:

```bash
sudo bash install.sh
bash install-ubuntu.sh --install-wezterm
```

The first command installs Bash markers. The second optionally installs native WezTerm from the [upstream signed APT repository](https://wezterm.org/install/linux.html#using-the-apt-repo) and creates the current user's launcher. **Do not run the second command through sudo**: it requests elevation only for package installation.

`--install-wezterm` may install `ca-certificates`, `curl`, `gnupg`, and `wezterm`, plus `/usr/share/keyrings/wezterm-fury.gpg` and `/etc/apt/sources.list.d/wezterm.list`. If WezTerm is already available, packages and repositories are not changed. If you already have a native `wezterm` executable, just run:

```bash
bash install-ubuntu.sh
```

Open **Terminal Command Tools (WezTerm)** from the application menu, or run:

```bash
~/.local/bin/terminal-command-tools
```

- **Ctrl+Shift+I** selects the last command.
- **Ctrl+Shift+O** selects its output.
- **Ctrl+Shift+C** copies the selection and leaves copy mode.
- **Esc** leaves selection mode without copying.

Use the `echo` check below. These shortcuts work in this application, not in a separate GNOME Terminal window. SSH destinations also need Bash markers. Wait for the prompt to return; old output and full-screen applications are not supported by these actions.

The isolated profile does not import or modify your `~/.wezterm.lua`, GNOME settings, or desktop-wide shortcuts. Each launcher invocation starts a separate process with this profile. Requirements: a graphical desktop, Python 3, and native WezTerm `20230320-124340-559cb7b0` or newer. Flatpak is not automatically supported.

Check or remove the launcher:

```bash
bash install-ubuntu.sh --check
bash install-ubuntu.sh --uninstall
```

Owned files: `~/.config/terminal-command-tools/wezterm.lua`, `~/.config/terminal-command-tools/installation.json`, `~/.local/bin/terminal-command-tools`, and `~/.local/share/applications/terminal-command-tools.desktop`. `XDG_CONFIG_HOME` and `XDG_DATA_HOME` are respected. Unowned files are never overwritten. Reinstallation verifies file hashes; uninstall first after editing them. Uninstall retains edited files, the WezTerm package and APT source, and the independently installed Bash integration.

Running this over SSH on a headless server does not create a graphical terminal on the client: install the Ubuntu launcher on the desktop computer where you use the terminal.

## 3. Install the Windows Terminal shortcuts

Download the **Windows ZIP** package, or clone the repository, on each Windows computer as well. Double-click **`install-windows.cmd`** in the extracted directory, or run this from PowerShell in that directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-windows.ps1
```

The installer configures Windows Terminal for the **current Windows user**, without administrator privileges. Run it once per computer and Windows account. It does not install Windows Terminal itself.

| Shortcut | Action |
| --- | --- |
| Ctrl+Shift+I | Select previous command |
| Ctrl+Shift+O | Select previous output |

It also enables `autoMarkPrompts` and `showMarksOnScrollbar` in the default profile settings. Existing equivalent shortcuts are reused. If everything is already configured, the file is not rewritten.

An explicit conflicting assignment causes installation to stop for that settings file without overwriting it. Choose alternative keys:

```powershell
.\install-windows.cmd -CommandKey ctrl+alt+i -OutputKey ctrl+alt+o
```

Built-in Terminal assignments on the chosen keys are overridden by the new user bindings. Other shortcuts remain unchanged. For custom keys, pass the same key parameters when checking or reinstalling.

### SSH to Bash: accurate command and output selection

Use a dedicated Windows Terminal profile that directly starts `ssh user@server` for SSH sessions with full Bash integration. Then select that existing profile by its name or GUID:

```powershell
.\install-windows.cmd -BashProfile "cloud"
.\install-windows.cmd -Mode Check -BashProfile "cloud"
```

This sets `autoMarkPrompts=false` **only in the selected profile**. The automatic Enter heuristic can classify the echoed SSH command as output before Bash sends its explicit output-start marker. Symptoms include Ctrl+Shift+O selecting the command and Ctrl+Shift+I selecting nothing. Explicit Bash markers still work with the heuristic disabled. Other profiles retain their settings.

The installer does not create an SSH connection or guess profile names. Names must be unambiguous; you can use the GUID from `settings.json`. For multiple profiles, call the PowerShell script with an array: `.\install-windows.ps1 -BashProfile "cloud","second-server"`. Running `ssh` inside a regular PowerShell profile still uses that profile's settings; open the dedicated SSH profile instead.

You can apply the fix to an existing installation without uninstalling it. `Check` also validates previously managed Bash profiles; `Uninstall` restores their earlier values while preserving later user edits. Open a **new tab** after applying the change: existing text markers are not repaired retroactively.

In a new session, run `printf 'FIRST LINE\nSECOND LINE\n'`. After the prompt returns, test **Esc → Ctrl+Shift+O** (both output lines) and **Esc → Ctrl+Shift+I** (only the command) separately.

This option is in the current repository source; the v1.2.0 release package does not include it. Use an up-to-date clone until the next release.

### Stable, Preview, unpackaged and portable installations

Automatic detection covers the Store Stable version, Preview and the standard unpackaged location. If more than one settings file is found, choose a channel:

```powershell
.\install-windows.cmd -Channel Stable
.\install-windows.cmd -Channel Preview
.\install-windows.cmd -Channel Unpackaged
```

`-Channel All` processes all detected configurations sequentially. It is not a single transaction: failure in a later configuration does not roll back earlier ones.

For a portable installation or a custom location, provide its settings file explicitly:

```powershell
.\install-windows.cmd -SettingsPath "D:\Terminal\settings\settings.json"
```

If no settings file exists yet, start Windows Terminal and open its settings first. The installer does not create a Terminal installation or guess portable paths.

### Backups, checking and uninstalling

Before changing a settings file, the installer creates a byte-for-byte backup beside it: `settings.json.terminal-command-marks.<identifier>.bak`. Keep the ownership ledger `settings.json.terminal-command-marks.state.json` for selective uninstallation.

```powershell
.\install-windows.cmd -Mode Check
.\install-windows.cmd -Mode Uninstall
```

Repeat `-Channel` or `-SettingsPath` when targeting a specific installation. `Check` only reads settings. Uninstallation removes unchanged entries owned by the installer and restores prior option values. Pre-existing shortcuts and later user changes are retained. Edited managed entries are left in place with a warning.

JSON comments and trailing commas are accepted. When settings change, the file is reserialized as JSON: formatting and comments remain in the backup, but are not preserved in the rewritten file. Close the settings editor before installing. Terminal normally reloads settings automatically; open a new window if necessary.

The launcher uses Windows PowerShell 5.1. The script also runs in PowerShell 7. `ExecutionPolicy Bypass` applies only to that process and does not change the system execution policy. Organization policies may still block scripts.

The Windows installer adds Terminal actions and **does not edit the local PowerShell profile**. Remote Bash still needs step 2. Local PowerShell, CMD and other shells need their own shell integration markers.

### Optional manual setup

In Windows Terminal, open **Settings → Actions** and assign the two actions above. Labels can vary by Terminal version.

In `settings.json`, merge these properties into the existing `profiles.defaults` object:

```json
"autoMarkPrompts": true,
"showMarksOnScrollbar": true
```

The underlying actions are `selectCommand` and `selectOutput`, each with `direction` set to `prev`. Modern Terminal versions store action definitions in `actions` and refer to their IDs in `keybindings`; older layouts can keep `keys` on action entries. The Windows installer handles both layouts.

## 4. Verify the shortcuts

Connect to the server from Windows Terminal. Run these as two separate commands:

```bash
echo FIRST
```

```bash
echo SECOND
```

Wait for the prompt after the second command. **Ctrl+Shift+O** should select `SECOND`; **Ctrl+Shift+I** should select `echo SECOND`. Copy the selection with your configured copy shortcut, usually Ctrl+Shift+C.

## Linux installation checks and tests

Check installed files and syntax:

```bash
bash install.sh --check
```

Run isolated Bash tests without installing or using sudo:

```bash
bash verify.sh
```

Tests cover custom prompts, scalar and array `PROMPT_COMMAND`, repeated loading, noninteractive shells and guards. The array test requires Bash 5.1+. These tests do not replace the Windows Terminal keyboard check above.

Run Windows installer tests on temporary fixtures without modifying your real Terminal settings:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\verify-windows.ps1
```

Run isolated Ubuntu installer tests without changing the desktop or installing packages:

```bash
python3 verify-ubuntu.py
```

Optional real semantic selection test on a virtual display (requires WezTerm, Xvfb and Openbox; does not use your desktop):

```bash
python3 verify-ubuntu-gui.py
```

## Updating

In your cloned server repository:

```bash
git pull --ff-only
sudo bash install.sh
```

For a downloaded package, replace the files with the newer version and rerun the installer. Reconnect SSH afterwards. Reinstalling does not duplicate managed hooks.

On Windows, rerunning the installer checks the current installation without duplicating entries. To change keys or repair modified managed settings, uninstall first and then install with the desired parameters.

## Uninstall Bash integration

```bash
sudo bash install.sh --uninstall
```

Close existing shells and reconnect. Uninstallation removes the managed hook and integration file, rather than restoring an entire old system bashrc over subsequent administrator changes. Any separate per-user integration previously installed in `~/.bashrc` remains independent.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| The whole SSH session is selected | Reconnect, run a new command, check `bash install.sh --check` and Terminal actions. |
| Only some users have integration | Confirm they use Bash with `printf '%s\n' "$BASH_VERSION"`. Their startup files may skip the system bashrc or overwrite `PROMPT_COMMAND`. |
| A custom prompt theme disables integration | Preserve its hooks and add `__tcm_prompt` after them if it replaces `PROMPT_COMMAND` after system initialization. |
| No markers are emitted | Check `printf '%s\n' "$TERM"`: an empty value or `dumb` disables integration. |
| Old output is still selected incorrectly | Markers apply to new commands after activation, not to existing scrollback. |
| Windows reports a shortcut conflict | Choose `-CommandKey` and/or `-OutputKey`; explicit conflicting assignments are never silently removed. |
| Windows cannot find settings | Start Terminal first, select `-Channel`, or supply the portable file through `-SettingsPath`. |
| It still works after uninstall | Close old shells and check for a separate per-user integration in `~/.bashrc`. |

Inspect the current Bash session:

```bash
declare -p PROMPT_COMMAND PS0 PS1
```

Look for `__tcm_prompt` in the hooks and `133` markers in the prompts. Do not replace the whole `PROMPT_COMMAND` if a theme or another tool already uses it.

## Requirements and changes

- Linux with Bash **4.4+**, `/etc/profile.d`, and `/etc/bash.bashrc` or `/etc/bashrc`.
- Existing array-based `PROMPT_COMMAND` requires Bash **5.1+**.
- Windows Terminal with shell integration support; stable markers are available from version **1.21**.
- Windows installer: Windows PowerShell **5.1** or PowerShell **7**, for the current account.
- Linux installation and removal require administrator privileges.
- Linux changes: `/etc/profile.d/terminal-command-marks.sh` and one managed line in each detected system bashrc. Backups are stored under `/var/backups/terminal-command-marks.*`.
- User startup files and SSH configuration are not edited.
- Only interactive Bash sessions loading system startup files are covered. Other shells or invocations bypassing those files need separate integration.
- The continuation prompt (`PS2`) is blank so multiline commands can be selected without extra prompt text.
- Command exit codes are not reported for marker colouring.
- Setting `TERMINAL_COMMAND_MARKS_DISABLE=1` before starting a new Bash skips integration. It does not strip markers from a prompt inherited from an already integrated shell.

## Packages and releases

The current version is recorded in `VERSION`. Each release has the three packages in the download table. Each contains only its relevant installers and tests, focused English/Polish instructions, license, version and changelog. Ubuntu Desktop also contains the Bash integration. This repository remains private: releases and downloads require repository access.

Check a downloaded ZIP on Windows:

```powershell
Get-FileHash .\terminal-command-tools-windows-1.2.0.zip -Algorithm SHA256
```

Compare the result with `SHA256SUMS.txt`. On Linux:

```bash
sha256sum --ignore-missing -c SHA256SUMS.txt
```

Maintainers can build the package from committed sources:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build-release.ps1
```

The three archives and `SHA256SUMS.txt` are written to `dist/`. The builder uses the committed `release-packages.json` manifest and sources from `HEAD`, and refuses to build with changes in tracked files. Git with `git archive --mtime` support is required. The user index is not replaced. A GitHub release points to tag `v<version>` at the same commit. GitHub-generated `Source code` archives contain the complete repository; they are not a fourth installer package.

Verify exact contents, committed source bytes and all three checksums (requires Python 3 and Git; run from the repository after building):

```powershell
python verify-release.py
```

The former project name was `bash-terminal-integration`. Existing `terminal-command-marks` installation paths, backups and ownership ledgers remain compatible so checking and uninstallation continue to work.

## License and references

Released under the [MIT License](LICENSE), copyright 2026 Artllex.

- [Microsoft: shell integration and OSC 133](https://learn.microsoft.com/en-us/windows/terminal/tutorials/shell-integration)
- [Microsoft: Terminal actions and keybindings](https://learn.microsoft.com/en-us/windows/terminal/customize-settings/actions)
- [Microsoft: Terminal settings locations](https://learn.microsoft.com/en-us/windows/terminal/faq)
