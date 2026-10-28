# Terminal Command Tools — Bash

[English](README.en.md) · [MIT](https://github.com/Artllex/terminal-command-tools/blob/v1.2.1/LICENSE)

Paczka instaluje systemowe znaczniki poleceń i wyników dla Basha na Linux, również w sesjach SSH. Nie instaluje terminala graficznego ani jego skrótów.

## Instalacja

```bash
tar -xzf terminal-command-tools-bash-1.2.1.tar.gz
cd terminal-command-tools-bash-1.2.1
sudo bash install.sh
```

Rozłącz SSH i połącz się ponownie. Zmiana obejmuje wszystkich użytkowników Basha korzystających z systemowych plików startowych. Nie wymaga restartu serwera.

## Kontrola i usunięcie

W katalogu rozpakowanej paczki:

```bash
bash install.sh --check
bash verify.sh
sudo bash install.sh --uninstall
```

Testy działają w oddzielnych powłokach i nie instalują integracji. Po odinstalowaniu zamknij stare sesje. Osobne integracje użytkowników w `~/.bashrc` nie są usuwane.

## Wymagania i zakres

- Bash 4.4+, `/etc/profile.d` i `/etc/bash.bashrc` lub `/etc/bashrc`.
- Tablicowy `PROMPT_COMMAND` wymaga Basha 5.1+; test wariantu tablicowego również.
- Instalacja wymaga `sudo`, zachowuje kopie w `/var/backups/terminal-command-marks.*`.
- Nie edytuje plików użytkowników ani SSH. Własny motyw nadpisujący `PROMPT_COMMAND` może wymagać dopisania `__tcm_prompt` na końcu jego hooków.
- Wygląd promptu jest zachowany; tekst kontynuacji `PS2` jest pusty. Stare wyniki nie dostają znaczników wstecz. Inne powłoki nie są obsługiwane.

## Skąd wziąć skróty

Na komputerze Windows zainstaluj [paczkę Windows](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.1/terminal-command-tools-windows-1.2.1.zip). Dla pulpitu Ubuntu wybierz [Ubuntu Desktop](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.1/terminal-command-tools-ubuntu-desktop-1.2.1.tar.gz), który już zawiera tę integrację Basha — nie musisz wtedy pobierać obu paczek na ten sam komputer.

W obsługiwanym terminalu wykonaj osobno `echo PIERWSZY`, potem `echo DRUGI`. Po powrocie promptu Ctrl+Shift+O powinno zaznaczyć wynik `DRUGI`, a Ctrl+Shift+I polecenie `echo DRUGI`. Domyślny GNOME Terminal nie ma tych akcji.

[Pełna instrukcja PL](https://github.com/Artllex/terminal-command-tools/blob/v1.2.1/README.md) · [Wydanie i SHA256SUMS.txt](https://github.com/Artllex/terminal-command-tools/releases/tag/v1.2.1)
