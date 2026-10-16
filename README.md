# Bash Terminal Integration

Integracja Basha umożliwiająca zaznaczanie poszczególnych poleceń i ich wyników w Windows Terminal, również przez SSH. Instalacja obejmuje wszystkich użytkowników serwera korzystających ze standardowych plików startowych Basha. Zachowuje wygląd promptu.

## 1. Pobierz na serwer Linux

```bash
git clone https://github.com/Artllex/bash-terminal-integration.git
cd bash-terminal-integration
```

Repozytorium jest prywatne: potrzebujesz dostępu do niego i uwierzytelnienia GitHub. Przy HTTPS użyj menedżera poświadczeń lub tokena, nie hasła konta GitHub. Nie umieszczaj tokena w adresie polecenia.

Alternatywnie pobierz **Code → Download ZIP** na zalogowanym koncie GitHub, rozpakuj archiwum i prześlij pliki na serwer. Instalator nie wymaga Gita: wystarczy `install.sh`. Do testów dołącz `verify.sh` w tym samym katalogu.

## 2. Zainstaluj

Na serwerze, w katalogu instalatora:

```bash
sudo bash install.sh
```

Podaj hasło administratora. Instalator wyświetli lokalizację kopii zapasowej i komunikat `Installed for all users`.

**Zamknij sesję SSH i połącz się ponownie.** Nie trzeba restartować serwera. Stare powłoki i wcześniejsze wyniki nie otrzymują znaczników wstecz.

## 3. Ustaw skróty w Windows Terminal

Na komputerze Windows otwórz **Ustawienia → Akcje** i przypisz:

| Akcja | Przykładowy skrót |
| --- | --- |
| Select previous command / Zaznacz poprzednie polecenie | Ctrl+Shift+I |
| Select previous output / Zaznacz poprzedni wynik | Ctrl+Shift+O |

Jeśli masz je już ustawione, zachowaj swoje skróty. Nazwy opcji mogą różnić się między wersjami Terminala.

W ustawieniach JSON dodaj do istniejącego obiektu `profiles.defaults`:

```json
"autoMarkPrompts": true,
"showMarksOnScrollbar": true
```

Pierwsza opcja włącza automatyczne znaczniki promptu; druga pokazuje znaczniki na pasku przewijania. Zachowaj inne ustawienia i poprawne przecinki.

Dla konfiguracji przez JSON poniższe obiekty opisują akcje w tablicy `actions`:

```json
{
  "command": { "action": "selectCommand", "direction": "prev" },
  "keys": "ctrl+shift+i"
},
{
  "command": { "action": "selectOutput", "direction": "prev" },
  "keys": "ctrl+shift+o"
}
```

To fragmenty konfiguracji, nie cały plik `settings.json`. Nie zastępuj nimi całych ustawień. Nowsze wersje mogą przechowywać przypisania w osobnej tablicy `keybindings`; najłatwiej skorzystać z ekranu Akcje.

## 4. Sprawdź działanie

W nowej sesji SSH wykonaj każde polecenie osobno:

```bash
echo PIERWSZY
```

```bash
echo DRUGI
```

Poczekaj na powrót promptu. **Ctrl+Shift+O** powinno zaznaczyć `DRUGI`, a **Ctrl+Shift+I** — `echo DRUGI`. Skopiuj zaznaczenie swoim skrótem kopiowania, zwykle Ctrl+Shift+C.

## Kontrola i testy

Sprawdzenie systemowej instalacji i składni:

```bash
bash install.sh --check
```

Testy w oddzielnych procesach Basha, bez instalowania i bez sudo:

```bash
bash verify.sh
```

Testy sprawdzają własny prompt, zwykły i tablicowy `PROMPT_COMMAND`, ponowne wczytanie oraz pomijanie powłok nieinteraktywnych. Wariant tablicowy wymaga Basha 5.1 lub nowszego. Test nie zastępuje próby skrótów w Windows Terminal.

## Aktualizacja

W katalogu sklonowanego repozytorium:

```bash
git pull --ff-only
sudo bash install.sh
```

Przy użyciu ZIP zastąp pliki nową wersją i ponownie uruchom instalator. Instalacja nie powiela zarządzanych wpisów. Następnie połącz się ponownie przez SSH.

## Odinstalowanie

```bash
sudo bash install.sh --uninstall
```

Zamknij istniejące sesje. Odinstalowanie usuwa zarządzany plik i linię w systemowym bashrc. Nie odtwarza całego starego pliku, dzięki czemu zachowuje późniejsze zmiany administratora. Wcześniejsza, osobna integracja użytkownika w `~/.bashrc` pozostaje niezależna.

## Rozwiązywanie problemów

| Objaw | Co sprawdzić |
| --- | --- |
| Zaznacza całą sesję SSH | Połącz się ponownie, wykonaj nowe polecenie i sprawdź `bash install.sh --check` oraz akcje Terminala. |
| Działa tylko u części użytkowników | Sprawdź Bash: `printf '%s\n' "$BASH_VERSION"`. Własne pliki startowe mogą omijać systemowy bashrc lub nadpisywać `PROMPT_COMMAND`. |
| Własny motyw wyłącza integrację | Jeśli motyw zastępuje `PROMPT_COMMAND`, dodaj funkcję `__tcm_prompt` na końcu jego hooków, zachowując istniejące polecenia. |
| Brak znaczników | Sprawdź `printf '%s\n' "$TERM"`: pusty typ terminala i `dumb` są pomijane. |
| Stary wynik zaznacza się źle | Znaczniki działają dla nowych poleceń po aktywacji. |
| Po odinstalowaniu nadal działa | Zamknij powłokę i sprawdź, czy masz osobną integrację w `~/.bashrc`. |

Diagnostyka bieżącej sesji:

```bash
declare -p PROMPT_COMMAND PS0 PS1
```

W hookach powinna występować funkcja `__tcm_prompt`, a w promptach znaczniki `133`. Nie nadpisuj całego `PROMPT_COMMAND`, jeśli korzysta z niego motyw lub inne narzędzie.

## Wymagania i zakres zmian

- Linux, Bash **4.4+**, `/etc/profile.d` oraz `/etc/bash.bashrc` lub `/etc/bashrc`.
- Istniejący tablicowy `PROMPT_COMMAND` wymaga Basha **5.1+**.
- Windows Terminal obsługujący integrację powłoki; znaczniki są stabilną funkcją od wersji 1.21.
- Instalacja i odinstalowanie wymagają administratora.
- Instalator dodaje `/etc/profile.d/terminal-command-marks.sh` i zarządzaną linię w systemowych plikach bashrc. Kopie zapisuje w `/var/backups/terminal-command-marks.*`.
- Nie edytuje plików użytkowników, konfiguracji SSH ani ustawień Windows Terminal.
- Obejmuje interaktywne sesje Basha wczytujące systemową konfigurację. Inne powłoki i uruchomienia omijające pliki startowe wymagają osobnej integracji.
- Tekst kontynuacji polecenia (`PS2`) jest pusty, aby nie trafiał do zaznaczenia wielowierszowych poleceń.
- Nie przekazuje kodów zakończenia do kolorowania znaczników.
- Ustawienie `TERMINAL_COMMAND_MARKS_DISABLE=1` przed uruchomieniem nowego Basha pomija integrację. Nie usuwa znaczników z odziedziczonego promptu już zintegrowanej powłoki.

Mechanizm korzysta ze [znaczników OSC 133 opisanych przez Microsoft](https://learn.microsoft.com/en-us/windows/terminal/tutorials/shell-integration).
