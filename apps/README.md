# Naše aplikace

Každá je samostatný program ve složce `apps/<jméno>`: `core/` (Rust bez Qt, s testy), `src/` (tenký most v C++), `qml/`, `translations/`. Vzhled a chování určuje [9. Design jazyk aplikací](../docs/specification/09-app-language.md).

## Pravidla
- Měň jen svou složku a svůj `tools/test-linux/scenario-<jméno>.sh`. Co chybí ve `design/` nebo v tokenech, obejdi u sebe a napiš to do zprávy.
- Bez commitu, bez instalací, nic nezveřejňovat. Závislosti jen z crates.io, málo a osvědčené.
- Texty zdrojově anglicky v `qsTr()`, čeština v `translations/<jméno>_cs.ts`. Kód a komentáře anglicky.
- Barvy, mezery, písma jen z `Tokens`. Hex barva v QML neprojde kontrolou.
- `PushButton` má výchozí alias `contents`, nepoužívej id `contents`. `ListView` přepisuje řádkům `x`, odsazený prvek patří do obalového Itemu.
- Dlouhá práce nikdy v hlavním vlákně. Soubor člověka se zapisuje stranou a přejmenuje až na konci.
- Testy ani scénáře se nedotýkají skutečných souborů, jen dočasné složky (`mktemp`).

## Sestavení a zkoušky
Na Windows v Git Bash, Linux je distribuce WSL `desktop-vyvoj`. Příkazy s proměnnými patří do skriptu, `wsl … bash -c` je rozbalí předčasně:

```bash
# skript.sh, spustit: MSYS_NO_PATHCONV=1 timeout 115 wsl -d desktop-vyvoj -- bash /mnt/c/…/skript.sh </dev/null
export BUILD=$HOME/build-<jméno> CORES=3
cd "<tenhle repozitář pod /mnt/c>"
bash tools/test-linux/zkousky.sh <složka na snímky> <jméno>
```

- Složka `~/build-<jméno>` sestaví jen tuhle aplikaci. První sestavení trvá déle, pusť ho na pozadí.
- Nikdy `wsl --shutdown`, `find /`, cizí složky sestavení ani jiné distribuce.
- Vzor scénáře: `scenario-dragging.sh`. Pomocné příkazy (`input`, `screenshot`, `over`, `detect`, `window`, `apply`) jsou v `shell.sh`.

## Hotovo znamená
Bez varování ve vlastním kódu, testy jádra prochází, scénář se skutečným klikáním prochází, snímky v tmavém i světlém motivu prohlédnuté a porovnané s aplikací Nastavení. Po dvou neúspěšných opravách téhož zastavit a popsat, co je známo.
