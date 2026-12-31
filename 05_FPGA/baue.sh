#!/bin/bash
# baue.sh: macht aus SystemVerilog eine Bitdatei für das Basys 3
# Aufruf: bash baue.sh <oberstes Modul> <alle Dateien>

export PATH="$HOME/openxc7/bin:$PATH"
db="$HOME/openxc7/share/nextpnr/external/prjxray-db/artix7"
chip=xc7a35tcpg236-1
top=$1
shift
mkdir -p bau                                # Zwischenschritte landen in bau/
set -e                                      # beim ersten Fehler aufhören

echo "1. Synthese"
yosys -q -p "read_verilog -sv $*; synth_xilinx -arch xc7 -flatten -top $top; write_json bau/$top.json; tee -o $top.txt stat"

# --freq 25: gilt für Takte, die nicht in basys3.xdc stehen, zum Beispiel clk25
echo "2. Platzieren und verdrahten"
nextpnr-xilinx --device $chip --freq 25 -o xdc=basys3.xdc -o fasm=bau/$top.fasm --json bau/$top.json > bau/$top.log 2>&1 ||
    { grep ERROR bau/$top.log; exit 1; }
grep -oE "[0-9.]+ MHz \((PASS|FAIL) at [0-9.]+ MHz\)" bau/$top.log | tail -1

echo "3. Bitdatei"
fasm2frames --part $chip --db-root $db bau/$top.fasm > bau/$top.frames
xc7frames2bit --part_file $db/$chip/part.yaml --part_name $chip --frm_file bau/$top.frames --output_file $top.bit
echo "$top.bit ist fertig"
