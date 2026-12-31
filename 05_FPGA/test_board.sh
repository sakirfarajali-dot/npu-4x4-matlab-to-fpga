#!/bin/bash
# test_board.sh: simuliert das ganze Board, ohne echtes Board
# Aufruf: bash test_board.sh            alle 100 Bilder, 5 Teile gleichzeitig (etwa 1 Minute)
#         bash test_board.sh falsch     Gegenprobe: ein falsches Gewicht muss einen Fehler geben
cd "$(dirname "$0")"
npu="../03_SystemVerilog/npu.sv $(sed 's#^#../03_SystemVerilog/#' ../03_SystemVerilog/teile.f)"
aus=$(mktemp -d)
trap 'rm -rf "$aus"' EXIT
set -e                                      # beim ersten Fehler aufhören

iverilog -g2012 -o $aus/uart test/tb_uart.sv uart_ein.sv uart_aus.sv 2> /dev/null
iverilog -g2012 -o $aus/board test/tb_npu_board.sv npu_board.sv steuerung.sv uart_ein.sv uart_aus.sv siebensegment.sv $npu

if [ "$1" = falsch ]; then
    vvp -n $aus/board +gruppen=1 +falsch && { echo "SCHLECHT: Fehler nicht gefunden"; exit 1; }
    echo "Gut: der Test findet den Fehler"
    exit 0
fi

vvp -n $aus/uart | grep -v finish
pids=()
for teil in 0 1 2 3 4; do
    vvp -n $aus/board +gruppen=5 +ab=$((5 * teil)) > $aus/teil$teil & pids+=($!)
done
gut=1
for teil in 0 1 2 3 4; do
    wait ${pids[$teil]} || gut=0
    echo "Teil $((teil + 1)):"; grep -v finish $aus/teil$teil
done
[ $gut = 1 ] && echo "ALLES RICHTIG" || { echo "FEHLER"; exit 1; }
