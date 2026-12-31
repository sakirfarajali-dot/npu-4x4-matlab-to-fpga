#!/bin/bash
# zeige_25d.sh: zeigt ein sky130-Layout in KLayout in 2.5D
# Aufruf: bash zeige_25d.sh [Datei.gds]     ohne Datei: das neueste mac_chip.gds

cd "$(dirname "$0")"
gds=${1:-$(ls -t runs/*/final/gds/mac_chip.gds | head -1)}
export GDS_DATEI="$(cd "$(dirname "$gds")" && pwd)/$(basename "$gds")"
export KLAYOUT_SKY130="$(ls -d ~/.ciel/ciel/sky130/versions/*/sky130A/libs.tech/klayout | head -1)"
skript="$PWD/zeige_25d.rb"

# Das Skript mit den Höhen dorthin kopieren, wo KLayout es findet
mkdir -p ~/.klayout/d25
cp "$KLAYOUT_SKY130/d25/sky130.lyd25" ~/.klayout/d25/

nix-shell ~/librelane/shell.nix --run "klayout -rm '$skript'"
