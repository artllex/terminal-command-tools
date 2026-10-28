# Terminal Command Tools

[Polski](README.md) | [English](README.en.md) · Licencja: [MIT](LICENSE)

**Wydania:** [najnowsze wydanie — trzy paczki](https://github.com/Artllex/terminal-command-tools/releases/latest) · [historia zmian](CHANGELOG.md).

Narzędzia do zaznaczania poszczególnych poleceń i ich wyników: integracja Basha, konfigurator skrótów Windows Terminal oraz osobny launcher WezTerm na pulpit Ubuntu. Działają również przez SSH. Instalacja znaczników Basha obejmuje wszystkich użytkowników serwera korzystających ze standardowych plików startowych i zachowuje wygląd promptu.

## Wybierz paczkę do pobrania — v1.2.0

| Paczka | Pobierz | Gdzie użyć |
| --- | --- | --- |
| Windows | [Windows ZIP](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-windows-1.2.0.zip) | Na każdym komputerze Windows: instalator skrótów Terminala. |
| Bash | [Bash tar.gz](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-bash-1.2.0.tar.gz) | Na serwerze Linux: integracja Basha bez terminala graficznego. |
| Ubuntu Desktop | [Ubuntu Desktop tar.gz](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/terminal-command-tools-ubuntu-desktop-1.2.0.tar.gz) | Na komputerze z pulpitem Ubuntu: launcher WezTerm oraz Bash. |

**Windows → SSH → Ubuntu:** paczka Windows na komputer, paczka Bash na serwer. **Pulpit Ubuntu:** wystarczy Ubuntu Desktop na tym komputerze. Archiwa tar.gz rozpakuj przez `tar -xzf nazwa-paczki.tar.gz` i wejdź do utworzonego katalogu. ZIP na Windows rozpakuj przez „Wyodrębnij wszystkie”.

[Pobierz SHA256SUMS.txt](https://github.com/Artllex/terminal-command-tools/releases/download/v1.2.0/SHA256SUMS.txt) — zawiera sumy wszystkich trzech paczek. Weryfikacja Linux z `--ignore-missing` sprawdza tylko pobrane archiwa.

## 1. Pobierz na serwer Linux

```bash
git clone https://github.com/Artllex/terminal-command-tools.git
cd terminal-command-tools
```

Repozytorium jest prywatne: potrzebujesz dostępu do niego i uwierzytelnienia GitHub. Przy HTTPS użyj menedżera poświadczeń lub tokena, nie hasła konta GitHub. Nie umieszczaj tokena w adresie polecenia.

Alternatywnie pobierz paczkę **Bash** z tabeli powyżej i prześlij ją na serwer. Rozpakuj ją poleceniem `tar -xzf terminal-command-tools-bash-1.2.0.tar.gz`, a następnie przejdź do `terminal-command-tools-bash-1.2.0`. Paczka zawiera instalator, test i własne instrukcje PL/ENG. Instalator nie wymaga Gita. Dla pulpitu Ubuntu wybierz paczkę Ubuntu Desktop, która zawiera już integrację Basha.

## 2. Zainstaluj

Na serwerze, w katalogu instalatora:

```bash
sudo bash install.sh
```

Podaj hasło administratora. Instalator wyświetli lokalizację kopii zapasowej i komunikat `Installed for all users`.

**Zamknij sesję SSH i połącz się ponownie.** Nie trzeba restartować serwera. Stare powłoki i wcześniejsze wyniki nie otrzymują znaczników wstecz.

## Skróty bezpośrednio na pulpicie Ubuntu

Domyślny **Terminal GNOME** nie ma odpowiedników akcji zaznaczania poprzedniego polecenia i wyniku z Windows Terminal. Samo przypisanie klawiszy przez `gsettings` nie doda tej funkcji. Konfigurator Ubuntu tworzy więc osobną aplikację **Terminal Command Tools (WezTerm)**, bez zmieniania domyślnego terminala i jego ustawień.

Na komputerze Ubuntu z pulpitem wykonaj w katalogu paczki:

```bash
sudo bash install.sh
bash install-ubuntu.sh --install-wezterm
```

Pierwsze polecenie instaluje znaczniki Basha. Drugie opcjonalnie doinstalowuje natywny WezTerm z [podpisanego repozytorium APT projektu](https://wezterm.org/install/linux.html#using-the-apt-repo), a następnie tworzy launcher dla bieżącego użytkownika. **Drugiego polecenia nie uruchamiaj przez `sudo`**: konfigurator sam poprosi o nie tylko przy instalowaniu pakietów.

Opcja `--install-wezterm` może dodać pakiety `ca-certificates`, `curl`, `gnupg`, `wezterm`, klucz `/usr/share/keyrings/wezterm-fury.gpg` i źródło `/etc/apt/sources.list.d/wezterm.list`. Jeśli WezTerm jest już dostępny, pakiety i źródła nie są zmieniane. Gdy masz WezTerm zainstalowany inną metodą jako natywne polecenie `wezterm`, wystarczy:

```bash
bash install-ubuntu.sh
```

Otwórz **Terminal Command Tools (WezTerm)** z menu aplikacji. Alternatywnie:

```bash
~/.local/bin/terminal-command-tools
```

- **Ctrl+Shift+I** zaznacza ostatnie polecenie.
- **Ctrl+Shift+O** zaznacza ostatni wynik.
- **Ctrl+Shift+C** kopiuje zaznaczenie i kończy tryb zaznaczania.
- **Esc** kończy zaznaczanie bez kopiowania.

Użyj próby z `echo` opisanej poniżej. Skróty działają w tej aplikacji, nie w równolegle otwartym GNOME Terminal. Przy SSH znaczniki Basha muszą być włączone również na serwerze docelowym. Zaczekaj na powrót promptu; stare wyniki i aplikacje pełnoekranowe nie są obsługiwane przez te akcje.

Profil WezTerm jest odizolowany: nie importuje ani nie edytuje Twojego `~/.wezterm.lua`, ustawień GNOME ani globalnych skrótów pulpitu. Każde uruchomienie launchera tworzy osobny proces z tym profilem. Wymaga graficznego pulpitu, Pythona 3 i natywnego WezTerm co najmniej `20230320-124340-559cb7b0`; Flatpak nie jest automatycznie obsługiwany.

Kontrola oraz usunięcie launchera:

```bash
bash install-ubuntu.sh --check
bash install-ubuntu.sh --uninstall
```

Konfigurator zapisuje własne pliki: `~/.config/terminal-command-tools/wezterm.lua`, `~/.config/terminal-command-tools/installation.json`, `~/.local/bin/terminal-command-tools` i `~/.local/share/applications/terminal-command-tools.desktop`. Respektuje `XDG_CONFIG_HOME` i `XDG_DATA_HOME`. Nie nadpisuje cudzych plików. Ponowna instalacja sprawdza sumy plików; po ich edycji najpierw odinstaluj. Odinstalowanie zachowuje edytowane pliki oraz WezTerm, jego źródło APT i osobno zainstalowaną integrację Basha.

Sam SSH do serwera bez pulpitu nie otworzy graficznego launchera na komputerze klienta — instalator Ubuntu uruchom na komputerze z pulpitem, na którym używasz terminala.

## 3. Zainstaluj skróty w Windows Terminal

Pobierz paczkę **Windows ZIP** lub sklonuj repozytorium również na komputer Windows. W rozpakowanym katalogu uruchom dwuklikiem **`install-windows.cmd`**, albo wykonaj w PowerShell:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-windows.ps1
```

Instalator konfiguruje Windows Terminal dla **bieżącego użytkownika Windows**, bez administratora. Nie instaluje samego Terminala. Uruchom go raz na każdym komputerze i koncie Windows, na którym potrzebujesz skrótów.

Dodaje:

- **Ctrl+Shift+I** — poprzednie polecenie.
- **Ctrl+Shift+O** — poprzedni wynik.
- `autoMarkPrompts` i `showMarksOnScrollbar` w ustawieniach domyślnych profili.

Jeśli takie skróty i opcje już istnieją, nie zapisuje pliku ponownie. Inne jawnie przypisane akcje na tych klawiszach powodują zatrzymanie instalacji dla danego pliku; wybierz wtedy inne skróty:

```powershell
.\install-windows.cmd -CommandKey ctrl+alt+i -OutputKey ctrl+alt+o
```

Wbudowane przypisania Terminala na wybranych klawiszach są zastępowane przez nowe przypisania użytkownika. Pozostałe skróty są zachowane. Dla niestandardowych klawiszy podawaj te same parametry również przy `-Mode Check` i ponownej instalacji.

### SSH do Basha: dokładne zaznaczanie poleceń i wyników

Dla sesji SSH z pełną integracją Basha używaj osobnego profilu Windows Terminal, który bezpośrednio uruchamia `ssh użytkownik@serwer`. Następnie wskaż jego nazwę lub GUID:

```powershell
.\install-windows.cmd -BashProfile "cloud"
.\install-windows.cmd -Mode Check -BashProfile "cloud"
```

Ta opcja ustawia `autoMarkPrompts=false` **tylko we wskazanym istniejącym profilu**. Automatyczna heurystyka Enter może oznaczyć echo polecenia SSH jako wynik, zanim Bash wyśle własny znacznik początku wyniku. Objaw: Ctrl+Shift+O obejmuje polecenie, a Ctrl+Shift+I nie zaznacza niczego. Jawne znaczniki Basha działają również bez tej heurystyki. Ustawienia pozostałych profili pozostają zachowane.

Instalator nie tworzy połączenia SSH ani nie zgaduje nazwy profilu. Nazwa musi być jednoznaczna; można użyć GUID z `settings.json`. Przy kilku profilach wywołaj skrypt PowerShell z tablicą: `.\install-windows.ps1 -BashProfile "cloud","drugi-serwer"`. Dla sesji `ssh` uruchomionej wewnątrz zwykłego profilu PowerShell nadal obowiązują ustawienia tego profilu — otwórz dedykowany profil SSH.

Poprawkę można zastosować do istniejącej instalacji bez odinstalowania. `Check` sprawdza też wcześniej objęte poprawką profile, a `Uninstall` przywraca ich wcześniejsze wartości, zachowując późniejsze edycje użytkownika. Po zmianie otwórz **nową kartę**; stare oznaczenia tekstu nie są naprawiane wstecznie.

W nowej sesji wykonaj `printf 'PIERWSZA LINIA\nDRUGA LINIA\n'`. Po powrocie promptu sprawdź oddzielnie **Esc → Ctrl+Shift+O** (obie linie wyniku) oraz **Esc → Ctrl+Shift+I** (samo polecenie).

Ta opcja jest dostępna w bieżącym kodzie repozytorium; paczka wydania v1.2.0 jej nie zawiera. Do czasu następnego wydania użyj aktualnego klonu repozytorium.

### Różne instalacje Terminala

Automatyczne wykrywanie obsługuje Stable ze sklepu, Preview i zwykłą instalację bez pakietu. Przy kilku znalezionych plikach wybierz kanał:

```powershell
.\install-windows.cmd -Channel Stable
.\install-windows.cmd -Channel Preview
.\install-windows.cmd -Channel Unpackaged
```

Opcja `-Channel All` przetwarza wszystkie znalezione konfiguracje kolejno. Nie jest jedną transakcją: błąd w późniejszej konfiguracji nie cofa wcześniejszych. Dla wersji przenośnej lub własnej lokalizacji podaj plik:

```powershell
.\install-windows.cmd -SettingsPath "D:\Terminal\settings\settings.json"
```

Jeśli plik jeszcze nie istnieje, uruchom Windows Terminal i otwórz jego ustawienia. Instalator nie tworzy nowej instalacji Terminala ani nie zgaduje lokalizacji wersji portable.

### Kopie, kontrola i cofnięcie zmian

Przed zapisem instalator tworzy kopię obok `settings.json` jako `settings.json.terminal-command-marks.<identyfikator>.bak`. Osobny plik `settings.json.terminal-command-marks.state.json` przechowuje informację, które wpisy dodał — zachowaj go do odinstalowania.

```powershell
.\install-windows.cmd -Mode Check
.\install-windows.cmd -Mode Uninstall
```

Przy użyciu `-Channel` lub `-SettingsPath` wskaż ten sam cel również do kontroli i odinstalowania. `Check` tylko odczytuje konfigurację. Odinstalowanie usuwa niezmienione wpisy dodane przez instalator i przywraca poprzednie wartości opcji, pozostawiając wcześniejsze skróty oraz późniejsze zmiany użytkownika. Edytowane wpisy pozostają z ostrzeżeniem.

Pliki JSON z komentarzami i końcowymi przecinkami są obsługiwane. Przy zmianie plik jest zapisywany ponownie jako JSON: formatowanie i komentarze nie są zachowywane, lecz pozostają w kopii `.bak`. Zamknij edytor ustawień przed instalacją. Terminal powinien automatycznie wczytać zmiany; w razie potrzeby otwórz nowe okno.

`ExecutionPolicy Bypass` dotyczy tylko uruchomionego procesu i nie zmienia polityki systemowej. Skrypt wymaga Windows PowerShell 5.1 lub PowerShell 7. Polityki organizacji mogą blokować lokalne skrypty.

Instalator Windows dodaje akcje Terminala; **nie modyfikuje profilu lokalnego PowerShella**. Przy SSH nadal potrzebna jest integracja Basha na serwerze z kroku 2. Lokalne CMD, PowerShell i inne powłoki wymagają własnych znaczników granic poleceń.

### Konfiguracja ręczna (opcjonalna)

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

Testy instalatora Windows na plikach tymczasowych, bez zmieniania Twoich ustawień Terminala:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\verify-windows.ps1
```

Testy konfiguratora Ubuntu bez instalowania pakietów i bez zmieniania pulpitu:

```bash
python3 verify-ubuntu.py
```

Opcjonalny test rzeczywistych zaznaczeń WezTerm na wirtualnym ekranie (wymaga WezTerm, Xvfb i Openbox; nie używa Twojego pulpitu):

```bash
python3 verify-ubuntu-gui.py
```

## Aktualizacja

W katalogu sklonowanego repozytorium:

```bash
git pull --ff-only
sudo bash install.sh
```

Przy użyciu paczki zastąp pliki nową wersją i ponownie uruchom instalator. Instalacja nie powiela zarządzanych wpisów. Następnie połącz się ponownie przez SSH.

Na Windows ponowne uruchomienie instalatora sprawdza konfigurację bez powielania wpisów. Przed zmianą klawiszy lub naprawą edytowanych zarządzanych wpisów odinstaluj integrację, a następnie zainstaluj ją z wybranymi parametrami.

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

## Paczki i wydania

Aktualna wersja znajduje się w pliku `VERSION`. Jedno wydanie ma trzy paczki opisane w tabeli pobierania. Każda zawiera odpowiednie instalatory i testy, własne instrukcje PL/ENG, licencję, wersję oraz historię zmian. Ubuntu Desktop zawiera też pliki paczki Bash. Repozytorium pozostaje prywatne: wydania i ich pliki wymagają dostępu do niego.

Sprawdzenie pobranej paczki na Windows:

```powershell
Get-FileHash .\terminal-command-tools-windows-1.2.0.zip -Algorithm SHA256
```

Porównaj wynik z `SHA256SUMS.txt`. Na Linux:

```bash
sha256sum --ignore-missing -c SHA256SUMS.txt
```

Odtworzenie paczki z zatwierdzonej wersji źródeł przez maintenera:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build-release.ps1
```

Trzy archiwa oraz `SHA256SUMS.txt` powstaną w `dist/`. Skrypt używa zatwierdzonego manifestu `release-packages.json` i źródeł z `HEAD`; odmawia budowania przy zmianach w śledzonych plikach. Wymaga Gita obsługującego `git archive --mtime`. Nie nadpisuje indeksu użytkownika. Wydanie GitHub wskazuje tag `v<wersja>` tego samego commita. Archiwa `Source code` dodawane przez GitHub są pełnym repozytorium, nie czwartą paczką instalacyjną.

Kontrola zawartości, zgodności z zatwierdzonymi źródłami i wszystkich trzech sum (wymaga Pythona 3 i Gita; uruchom w repozytorium po zbudowaniu paczek):

```powershell
python verify-release.py
```

Wcześniejsza nazwa projektu to `bash-terminal-integration`. Techniczne nazwy `terminal-command-marks` w istniejących instalacjach, kopiach i plikach stanu pozostają zgodne, aby nadal działało ich sprawdzanie i odinstalowanie.

## Licencja

[MIT](LICENSE), copyright 2026 Artllex. Pełna instrukcja angielska: [README.en.md](README.en.md).
