# Terminal Command Tools — Bash

[Polski](README.md) · [MIT](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/LICENSE)

System-wide command/output markers for Bash on Linux, including SSH sessions. This package does not install a graphical terminal or its shortcuts.

## Install

```bash
tar -xzf terminal-command-tools-bash-1.2.0.tar.gz
cd terminal-command-tools-bash-1.2.0
sudo bash install.sh
```

Disconnect and reconnect SSH. Integration applies to users whose Bash sessions load system startup files. A server restart is not needed.

## Check and uninstall

From the extracted package directory:

```bash
bash install.sh --check
bash verify.sh
sudo bash install.sh --uninstall
```

Tests use separate shells without installing anything. Close old sessions after removal. Separate per-user integrations in `~/.bashrc` are not removed.

## Requirements and changes

- Bash 4.4+, `/etc/profile.d`, and `/etc/bash.bashrc` or `/etc/bashrc`.
- Array-based `PROMPT_COMMAND`, and the corresponding test, require Bash 5.1+.
- Installation requires `sudo`; backups are saved under `/var/backups/terminal-command-marks.*`.
- User startup files and SSH configuration are not edited. A theme replacing `PROMPT_COMMAND` may need `__tcm_prompt` appended after its own hooks.
- Prompt appearance is retained; continuation prompt `PS2` is blank. Old output is not marked retroactively. Other shells are not covered.

## Configure the terminal shortcuts

On Windows, install the [Windows package](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-windows-1.2.0.zip). For the Ubuntu desktop, use [Ubuntu Desktop](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-ubuntu-desktop-1.2.0.tar.gz), which already includes this Bash integration; both Linux packages are not needed on the same computer.

Run `echo FIRST`, then `echo SECOND` as separate commands in a supported terminal. Once the prompt returns, Ctrl+Shift+O should select `SECOND`; Ctrl+Shift+I should select `echo SECOND`. Default GNOME Terminal does not expose these actions.

[Full English guide](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/README.en.md) · [Release and SHA256SUMS.txt](https://github.com/Artllex/terminal-command-tools/releases/tag/v1.2.0)
