Integracja Basha z wybieraniem polecen i wynikow w Windows Terminal

Instalacja na cloud i innych serwerach:
  sudo bash install.sh

Kontrola instalacji:
  bash install.sh --check

Odinstalowanie:
  sudo bash install.sh --uninstall

Po instalacji otworz nowa sesje SSH. Wykonaj osobno:
  echo PIERWSZY
  echo DRUGI
Skrot selectOutput powinien wybrac DRUGI; selectCommand: echo DRUGI.
Skroty klawiszowe ustawia sie osobno w Windows Terminal.

Wymagania: Linux, Bash >= 4.4, /etc/profile.d oraz /etc/bash.bashrc
lub /etc/bashrc. Istniejacy PROMPT_COMMAND w formie tablicy wymaga
Basha >= 5.1. Nie wymaga pakietow, restartu ani zmian w SSH.

Instalator dodaje /etc/profile.d/terminal-command-marks.sh i jedna
linie do systemowego pliku bashrc. Zachowuje jego kopie w
/var/backups/terminal-command-marks.*. Nie zmienia plikow uzytkownikow.
Ponowna instalacja nie powiela hookow. Odinstalowanie usuwa tylko
zarzadzana linie i plik integracji; nie przywraca starej kopii calego bashrc.

Integracja obejmuje interaktywne sesje Basha korzystajace z systemowych
plikow startowych, w tym SSH i sudo -i. Nie obejmuje innych powlok,
bash --norc/--noprofile ani powlok uruchomionych przed instalacja.
Niestandardowa konfiguracja uzytkownika, ktora pozniej calkowicie
nadpisuje PROMPT_COMMAND, moze wymagac dodania funkcji __tcm_prompt
na koncu swoich hookow. Wlasny PS1 i kolory sa zachowane.
PS2 (tekst kontynuacji polecenia) jest pusty, aby nie trafial do zaznaczenia.
Stare wyniki sprzed wlaczenia integracji nie dostaja znacznikow wstecz.
Integracja nie podaje kodow sukcesu/bledu do kolorowania znacznikow.

Wylaczenie dla pojedynczego uzytkownika: ustaw wczesniej w srodowisku
TERMINAL_COMMAND_MARKS_DISABLE=1 (np. przez ~/.ssh/environment,
jesli serwer zezwala) albo uruchom Bash z --norc --noprofile.

Protokol OSC 133 A/B/C/D:
https://learn.microsoft.com/en-us/windows/terminal/tutorials/shell-integration
