# Bash Terminal Integration

System-wide Bash integration for selecting individual commands and their output in Windows Terminal, including over SSH. Uses OSC 133 markers and preserves the user's prompt text and colours.

## Install

```bash
sudo bash install.sh
```

Reconnect SSH or start a new interactive Bash session after installation. Configure `selectCommand` and `selectOutput` shortcuts separately in Windows Terminal.

Requires Linux, Bash 4.4 or later, `/etc/profile.d`, and either `/etc/bash.bashrc` or `/etc/bashrc`. Existing array-based `PROMPT_COMMAND` requires Bash 5.1 or later. Custom shell startup files that replace `PROMPT_COMMAND` after system initialization may need manual integration.

## Verify and uninstall

```bash
bash verify.sh
bash install.sh --check
sudo bash install.sh --uninstall
```

The installer backs up system configuration under `/var/backups/terminal-command-marks.*`. It does not edit users' startup files. Uninstallation removes only its managed system hook; close existing shells to deactivate it.

The integration blanks the continuation prompt (`PS2`) for multiline command selection. It does not report command exit codes for marker colouring. Old output is not marked retroactively.

See [the Polish instructions](README.txt) for additional details and [Microsoft's shell integration documentation](https://learn.microsoft.com/en-us/windows/terminal/tutorials/shell-integration) for the protocol.
