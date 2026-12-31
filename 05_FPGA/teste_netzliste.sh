#!/bin/bash
# teste_netzliste.sh: simuliert genau die Schaltung, aus der npu_board.bit gemacht wurde
# (LUTs, Flipflops, DSPs, RAM-Blöcke), mit echter UART-Geschwindigkeit. Vorher baue.sh laufen lassen.
# Aufruf: bash teste_netzliste.sh       etwa 2 Minuten, 4 Bilder
cd "$(dirname "$0")"
set -e
zellen=$(yosys-config --datdir)/xilinx/cells_sim.v
aus=$(mktemp -d)
trap 'rm -rf "$aus"' EXIT

# Netzliste als Verilog. Die RAM-Blöcke sind am Anfang leer, ihre INIT-Zeilen fallen weg
yosys -q -p "read_json bau/npu_board.json; write_verilog -noattr $aus/n.v"
grep -E "^ +\.INITP?_[0-9A-F]+\(256'h" $aus/n.v | grep -qv "'hx*)" && { echo "RAM ist nicht leer"; exit 1; }
grep -vE "^ +\.INITP?_[0-9A-F]+\(256'h" $aus/n.v > $aus/netz.v

# Modelle der Zellen von yosys, nur der RAM-Block kommt von uns
python3 - "$zellen" $aus/zellen.v <<'P'
import re, sys
t = open(sys.argv[1]).read()
t = re.sub(r"\nmodule RAMB(18|36)E1 \(.*?\nendmodule", "", t, flags=re.S)
open(sys.argv[2], "w").write(t)
P

verilator --binary --timing -j 4 -O3 --x-initial 0 -Wno-fatal -Wno-lint -Wno-style -DNETZLISTE \
    --top-module tb_npu_board --Mdir $aus/v -o sim $aus/netz.v $aus/zellen.v test/ramb18_modell.v test/tb_npu_board.sv > $aus/log 2>&1 ||
    { grep -A3 "%Error" $aus/log | head -20; exit 1; }
$aus/v/sim +gruppen=1 "$@" | grep -v "^- "
