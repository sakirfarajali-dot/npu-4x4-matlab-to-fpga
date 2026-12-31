#!/bin/bash
# zeige_chip.sh: öffnet den Chip mit Pad-Rahmen in KLayout, mit richtigen Farben und Namen
# Aufruf: bash zeige_chip.sh        normale Ansicht
#         bash zeige_chip.sh 25d    dazu die 2.5D-Ansicht (braucht mehr Zeit)

cd "$(dirname "$0")"
# Die neueste GDS-Datei, die KLayout zusammengebaut hat
export GDS_DATEI="$(ls -t "$PWD"/runs/npu2/*-klayout-streamout*/chip_top.klayout.gds 2>/dev/null | head -1)"
export KLAYOUT_SKY130="$(ls -d ~/.ciel/ciel/sky130/versions/*/sky130A/libs.tech/klayout | head -1)"

if [ ! -f "$GDS_DATEI" ]; then
    echo "Es gibt noch keine GDS-Datei."
    exit 1
fi

if [ "$1" = "25d" ]; then
    mkdir -p ~/.klayout/d25
    cp "$KLAYOUT_SKY130/d25/sky130.lyd25" ~/.klayout/d25/
    # Der ganze Chip ist fuer 2.5D zu gross, deshalb zuerst eine leichte Kopie bauen
    LEICHT="$PWD/chip_top_25d.gds"
    if [ "$GDS_DATEI" -nt "$LEICHT" ]; then
        nix-shell ~/librelane/shell.nix --run "python3 '$PWD/leicht_25d.py' '$GDS_DATEI' '$LEICHT'"
    fi
    export GDS_DATEI="$LEICHT"
    nix-shell ~/librelane/shell.nix --run "klayout -rm '$PWD/zeige_25d.rb'"
else
    nix-shell ~/librelane/shell.nix --run "klayout -l '$KLAYOUT_SKY130/tech/sky130A.lyp' '$GDS_DATEI'"
fi
