#!/bin/bash
# pruefe_drc.sh: öffnet die MAC-Einheit in KLayout MIT dem Sky130-Menü
# Danach im Menü: Efabless sky130 -> Run DRC (Full)
# Aufruf: bash pruefe_drc.sh           Fenster öffnen, selbst klicken
#         bash pruefe_drc.sh sofort    Prüfung startet von allein

cd "$(dirname "$0")"
export KLAYOUT_PATH="$(ls -d ~/.ciel/ciel/sky130/versions/*/sky130A/libs.tech/klayout | head -1)"
export KLAYOUT_SKY130="$KLAYOUT_PATH"
GDS="$(ls -t "$PWD"/runs/*/final/klayout_gds/mac_chip.klayout.gds | head -1)"
SOFORT=""
[ "$1" = "sofort" ] && SOFORT="-rm '$PWD/drc_sofort.rb'"
nix-shell ~/librelane/shell.nix --run "klayout -e -l '$KLAYOUT_PATH/tech/sky130A.lyp' '$GDS' $SOFORT"
