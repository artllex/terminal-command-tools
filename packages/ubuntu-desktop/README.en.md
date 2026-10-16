# Terminal Command Tools — Ubuntu Desktop

[Polski](README.md) · [MIT](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/LICENSE)

Includes Bash integration and a separate **Terminal Command Tools (WezTerm)** Ubuntu desktop launcher. It leaves the default terminal, GNOME settings and existing WezTerm configuration unchanged.

## Install on the Ubuntu desktop computer

```bash
tar -xzf terminal-command-tools-ubuntu-desktop-1.2.0.tar.gz
cd terminal-command-tools-ubuntu-desktop-1.2.0
sudo bash install.sh
bash install-ubuntu.sh --install-wezterm
```

**Do not run the second installer through sudo**: it configures the current user and requests elevation only for package installation. If a native `wezterm` executable is already available, use `bash install-ubuntu.sh` instead.

`--install-wezterm` may add WezTerm, `ca-certificates`, `curl`, `gnupg`, and the [signed upstream WezTerm APT source](https://wezterm.org/install/linux.html#using-the-apt-repo). That stage is skipped when WezTerm is already available.

Open **Terminal Command Tools (WezTerm)** from the application menu, or run:

```bash
~/.local/bin/terminal-command-tools
```

- **Ctrl+Shift+I** — last command.
- **Ctrl+Shift+O** — last output.
- **Ctrl+Shift+C** — copy and leave selection mode.
- **Esc** — leave selection mode.

In a new window, run `echo FIRST` and `echo SECOND` separately. Once the prompt returns, verify selection of `SECOND` and `echo SECOND`. These shortcuts work in the WezTerm launcher, not GNOME Terminal.

## Check and test

```bash
bash install.sh --check
bash install-ubuntu.sh --check
bash verify.sh
python3 verify-ubuntu.py
```

Optional real selection test on a virtual display: `python3 verify-ubuntu-gui.py` (requires WezTerm, Xvfb and Openbox).

## Uninstall

```bash
bash install-ubuntu.sh --uninstall
sudo bash install.sh --uninstall
```

The WezTerm package and APT source, pre-existing configuration and edited launcher files are retained. Remove Bash integration only if you do not still need it for SSH from other computers. Close existing shells afterwards.

Requires a Linux desktop, Python 3, Bash 4.4+ (array hooks require 5.1+), and native WezTerm `20230320-124340-559cb7b0` or newer. Flatpak is not detected. Owned files are stored under `~/.config/terminal-command-tools`, `~/.local/bin`, and `~/.local/share/applications`; `XDG_CONFIG_HOME` and `XDG_DATA_HOME` are respected.

## SSH and package selection

Install only the [Bash package](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-bash-1.2.0.tar.gz) on a remote headless server. Install this Desktop package on the computer whose screen you use. Running it over SSH on a server does not open a terminal on the client.

[Full English guide](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/README.en.md) · [Release and SHA256SUMS.txt](https://github.com/Artllex/terminal-command-tools/releases/tag/v1.2.0)
