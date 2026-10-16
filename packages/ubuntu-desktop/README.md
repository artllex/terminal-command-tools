# Terminal Command Tools — Ubuntu Desktop

[English](README.en.md) · [MIT](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/LICENSE)

Paczka zawiera integrację Basha oraz osobny launcher **Terminal Command Tools (WezTerm)** dla pulpitu Ubuntu. Nie zmienia domyślnego terminala i nie edytuje ustawień GNOME ani istniejącego WezTerm.

## Instalacja na komputerze z pulpitem Ubuntu

```bash
tar -xzf terminal-command-tools-ubuntu-desktop-1.2.0.tar.gz
cd terminal-command-tools-ubuntu-desktop-1.2.0
sudo bash install.sh
bash install-ubuntu.sh --install-wezterm
```

Drugiego instalatora **nie uruchamiaj przez sudo**: konfiguruje bieżącego użytkownika i sam poprosi o uprawnienia przy instalowaniu pakietów. Jeśli natywne polecenie `wezterm` jest już dostępne, wystarczy `bash install-ubuntu.sh`.

`--install-wezterm` może dodać WezTerm, `ca-certificates`, `curl`, `gnupg` oraz [podpisane źródło APT WezTerm](https://wezterm.org/install/linux.html#using-the-apt-repo). Jeśli WezTerm już istnieje, ten etap jest pomijany.

Otwórz **Terminal Command Tools (WezTerm)** z menu aplikacji lub uruchom:

```bash
~/.local/bin/terminal-command-tools
```

- **Ctrl+Shift+I** — ostatnie polecenie.
- **Ctrl+Shift+O** — ostatni wynik.
- **Ctrl+Shift+C** — skopiuj i zakończ zaznaczanie.
- **Esc** — zakończ zaznaczanie.

W nowym oknie wykonaj osobno `echo PIERWSZY` i `echo DRUGI`. Po powrocie promptu sprawdź zaznaczanie `DRUGI` i `echo DRUGI`. Te skróty działają w launcherze WezTerm, nie w GNOME Terminal.

## Kontrola i testy

```bash
bash install.sh --check
bash install-ubuntu.sh --check
bash verify.sh
python3 verify-ubuntu.py
```

Opcjonalny test rzeczywistych zaznaczeń na wirtualnym ekranie: `python3 verify-ubuntu-gui.py` (wymaga WezTerm, Xvfb i Openbox).

## Odinstalowanie

```bash
bash install-ubuntu.sh --uninstall
sudo bash install.sh --uninstall
```

Zachowuje pakiet WezTerm i jego źródło APT, wcześniejsze ustawienia oraz edytowane pliki launchera. Integrację Basha usuwaj tylko wtedy, gdy nie potrzebujesz jej również do SSH z innych komputerów. Po zmianie zamknij stare powłoki.

Wymagania: pulpit Linux, Python 3, Bash 4.4+ (tablicowe hooki wymagają 5.1+), natywny WezTerm co najmniej `20230320-124340-559cb7b0`. Flatpak nie jest wykrywany. Launcher zapisuje własne pliki pod `~/.config/terminal-command-tools`, `~/.local/bin` i `~/.local/share/applications`; respektuje `XDG_CONFIG_HOME` i `XDG_DATA_HOME`.

## SSH i wybór paczki

Na zdalnym serwerze bez pulpitu zainstaluj tylko [paczkę Bash](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-bash-1.2.0.tar.gz). Tę paczkę Desktop instaluj na komputerze, na którego ekranie pracujesz. Uruchomienie jej przez SSH na serwerze nie otworzy terminala na komputerze klienta.

[Pełna instrukcja PL](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/README.md) · [Wydanie i SHA256SUMS.txt](https://github.com/Artllex/terminal-command-tools/releases/tag/v1.2.0)
