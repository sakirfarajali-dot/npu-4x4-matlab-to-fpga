#!/bin/bash
# teste_pads.sh: laesst tb_npu oder tb_ziffern auf dem ganzen Chip mit Pads laufen
# Aufruf: bash teste_pads.sh npu      oder      bash teste_pads.sh ziffern
T=${1:-npu}
HIER="$(cd "$(dirname "$0")" && pwd)"
IO="$(ls -d ~/.ciel/ciel/sky130/versions/*/sky130A/libs.ref/sky130_fd_io/verilog | head -1)"
TMP="$(mktemp -d)"
cd "$HIER/../03_SystemVerilog" || exit 1        # hier liegt testdaten/
sed 's/npu dut (/npu_mit_pads dut (/' test/tb_$T.sv > "$TMP/tb.sv"
iverilog -g2012 -DUSE_POWER_PINS -DFUNCTIONAL -I "$HIER" -s tb_$T -o "$TMP/chip.vvp" \
    -c teile.f npu.sv "$HIER/chip_top.sv" "$HIER/npu_mit_pads.sv" \
    "$IO/sky130_fd_io.v" "$IO/sky130_ef_io.v" "$TMP/tb.sv" 2>&1 | grep -iE 'error|syntax' | head
vvp -n "$TMP/chip.vvp" | tail -8
rm -r "$TMP"
