Terminal Command Tools

Polska instrukcja krok po kroku: README.md
Complete English instructions: README.en.md
License: MIT (LICENSE)

Releases / wydania:
  https://github.com/artllex/terminal-command-tools/releases/latest
  Windows: terminal-command-tools-windows-<version>.zip
  Bash: terminal-command-tools-bash-<version>.tar.gz
  Ubuntu Desktop: terminal-command-tools-ubuntu-desktop-<version>.tar.gz
  Download checksum / suma kontrolna: SHA256SUMS.txt

Linux server / serwer Linux:
  sudo bash install.sh
  bash install.sh --check
  sudo bash install.sh --uninstall

Windows: double-click / uruchom install-windows.cmd
  install-windows.cmd -Mode Check
  install-windows.cmd -Mode Uninstall

Ubuntu desktop / pulpit Ubuntu:
  bash install-ubuntu.sh --install-wezterm
  bash install-ubuntu.sh --check
  bash install-ubuntu.sh --uninstall
Creates a separate WezTerm launcher; GNOME Terminal remains unchanged.
Tworzy osobny launcher WezTerm; nie zmienia GNOME Terminal.

Default shortcuts / domyslne skroty:
  Ctrl+Shift+I = previous command / poprzednie polecenie
  Ctrl+Shift+O = previous output / poprzedni wynik

For SSH install both parts: Bash on the server, Windows shortcuts on each PC.
Dla SSH zainstaluj obie czesci: Bash na serwerze, skroty na kazdym PC.
