#!/bin/bash
# simuliere_kabel.sh: spielt das Board für teste_board.m, wenn kein echtes da ist
# Aufruf: bash simuliere_kabel.sh <Ordner mit senden.txt>, schreibt dort antwort.txt
export PATH="/opt/homebrew/bin:$PATH"       # MATLAB kennt den Homebrew-Ordner nicht
cd "$(dirname "$0")"
npu="../03_SystemVerilog/npu.sv $(sed 's#^#../03_SystemVerilog/#' ../03_SystemVerilog/teile.f)"
iverilog -g2012 -o "$1/kabel" test/tb_kabel.sv npu_board.sv steuerung.sv uart_ein.sv uart_aus.sv siebensegment.sv $npu &&
vvp -n "$1/kabel" "+ordner=$1"
