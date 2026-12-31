#!/bin/bash
# zeige_chip.sh: öffnet den fertigen NPU-Chip in KLayout, mit richtigen Farben und Namen
# Aufruf: bash zeige_chip.sh        normale Ansicht
#         bash zeige_chip.sh 25d    dazu die 2.5D-Ansicht (braucht mehr Zeit)

cd "$(dirname "$0")"
# Die neueste GDS-Datei, die KLayout zusammengebaut hat
export GDS_DATEI="$(ls -t "$PWD"/runs/npu/*-klayout-streamout*/npu_chip.klayout.gds 2>/dev/null | head -1)"
export KLAYOUT_SKY130="$(ls -d ~/.ciel/ciel/sky130/versions/*/sky130A/libs.tech/klayout | head -1)"

if [ ! -f "$GDS_DATEI" ]; then
    echo "Es gibt noch keine GDS-Datei."
    exit 1
fi

if [ "$1" = "25d" ]; then
    mkdir -p ~/.klayout/d25
    cp "$KLAYOUT_SKY130/d25/sky130.lyd25" ~/.klayout/d25/
    nix-shell ~/librelane/shell.nix --run "klayout -rm '$PWD/zeige_25d.rb'"
else
    nix-shell ~/librelane/shell.nix --run "klayout -l '$KLAYOUT_SKY130/tech/sky130A.lyp' '$GDS_DATEI'"
fi
