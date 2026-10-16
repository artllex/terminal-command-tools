# Terminal Command Tools — Windows

[English](README.en.md) · [MIT](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/LICENSE)

Ta paczka konfiguruje skróty Windows Terminal dla bieżącego użytkownika. Nie zawiera instalatora Basha ani Ubuntu Desktop.

## Instalacja

Rozpakuj ZIP, a następnie uruchom dwuklikiem **install-windows.cmd**. Nie wymaga administratora. Windows Terminal musi być wcześniej zainstalowany i uruchomiony przynajmniej raz.

Alternatywnie, w katalogu paczki:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-windows.ps1
```

- **Ctrl+Shift+I** — zaznacz poprzednie polecenie.
- **Ctrl+Shift+O** — zaznacz poprzedni wynik.

Instalator włącza też obsługę znaczników promptu i ich widoczność na pasku przewijania. Zachowuje inne ustawienia i robi kopię przed zmianą. Istniejące równoważne skróty są zachowywane; jawne konflikty zatrzymują zmianę danego pliku.

## Inny kanał lub klawisze

```powershell
.\install-windows.cmd -Channel Stable
.\install-windows.cmd -Channel Preview
.\install-windows.cmd -SettingsPath "D:\Terminal\settings\settings.json"
.\install-windows.cmd -CommandKey ctrl+alt+i -OutputKey ctrl+alt+o
```

Automatyczne wykrywanie obsługuje Stable, Preview i Unpackaged. Przy kilku znalezionych instalacjach wybierz kanał. `-Channel All` przetwarza je kolejno, bez wspólnego wycofywania zmian przy błędzie.

## Kontrola, test i usunięcie

```powershell
.\install-windows.cmd -Mode Check
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\verify-windows.ps1
.\install-windows.cmd -Mode Uninstall
```

Do kontroli i odinstalowania podawaj ten sam kanał lub ścieżkę; przy kontroli niestandardowych skrótów również ich klawisze. Testy używają plików tymczasowych. Odinstalowanie zachowuje wcześniejsze skróty i późniejsze edycje. Zachowaj plik `settings.json.terminal-command-marks.state.json` do odinstalowania. Kopie mają nazwę `settings.json.terminal-command-marks.<id>.bak`.

Wymagania: Windows PowerShell 5.1 lub PowerShell 7, Windows Terminal 1.21+. Instalator przepisuje zmieniany JSON, więc komentarze i formatowanie pozostają tylko w kopii zapasowej. `ExecutionPolicy Bypass` obowiązuje tylko dla procesu.

## Windows → SSH → Linux

Na serwerze Linux potrzebujesz osobnej [paczki Bash](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-bash-1.2.0.tar.gz). Zainstaluj ją tam, a potem połącz się ponownie przez SSH. Instalator Windows nie dodaje znaczników do lokalnego PowerShella.

Połącz się z serwerem i wykonaj osobno `echo PIERWSZY`, potem `echo DRUGI`. Po powrocie promptu Ctrl+Shift+O powinno zaznaczyć `DRUGI`, a Ctrl+Shift+I — `echo DRUGI`.

[Pełna instrukcja PL](https://github.com/Artllex/terminal-command-tools/blob/v1.2.0/README.md) · [Wydanie i SHA256SUMS.txt](https://github.com/Artllex/terminal-command-tools/releases/tag/v1.2.0)
