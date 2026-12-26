# Testovací Linux

Ubuntu 26.04 ve WSL pod názvem `desktop-vyvoj`, Plasma a KWin 6.6.7. Uživatel `leven` bez hesla, správce přes `-u root`. Disk: `%USERPROFILE%\WSL\desktop-vyvoj`.

Náš shell: sestavení, testy a scénáře se skutečným klikáním a psaním. Výsledky a snímky skončí ve složce:

    wsl -d desktop-vyvoj -- tools/test-linux/zkousky.sh /tmp/results

| Soubor | Co dělá |
|---|---|
| `build.sh` | sestaví celý projekt do `~/build` a spustí testy jádra |
| `shell.sh` | pustí shell nad KWin a provede jeden scénář `scenario-*.sh` |
| `input.c` | myš a klávesnice pro scénáře |
| `../demo/` | živá ukázka na obrazovce Windows, pouští se souborem `Vyzkoušet prostředí.cmd` |
| `../fonts.py` | připraví písmo do `design/fonts` |

Snímek běžné Plasmy pro porovnání, spustit ze složky projektu:

    wsl -d desktop-vyvoj -- tools/test-linux/plasma.sh /tmp/screenshot.png 1600 900 -- dolphin

Založení znovu: `wsl --install Ubuntu-26.04 --name desktop-vyvoj --location <složka> --no-launch`, pak jako root `preparation.sh`.
Vypnutí jen tohoto systému: `wsl --terminate desktop-vyvoj`. Nepoužívat `wsl --shutdown`, shodí i Docker a ostatní systémy.

## Meze

- KWin se přímo do okna na Windows spustit nedá. Ukázka proto běží bez obrazovky a její obraz se posílá přímým spojením do `Frame.cs`. Přes WSLg prošlo při 2560×1440 jen 6 až 12 snímků za sekundu.
- Ukázka kreslí na grafické kartě, `CARD=0` vrátí procesor. Zkoušky naopak, tam ji zapne `CARD=1`. Co KWin na kartě ve WSL potřebuje navíc, je v `../demo/card.sh`.
- Zkouškám grafiku počítá procesor (llvmpipe). Plynulost, spotřeba a výkon se tu měřit nedají.
- Přihlášení, zámek, uspání, více monitorů a start systému patří na skutečný počítač.
- Uživatelské systemd při startu hlásí chybu, prostředí to neblokuje. Obnovu po pádu přes systemd tu zatím nejde ověřit.
