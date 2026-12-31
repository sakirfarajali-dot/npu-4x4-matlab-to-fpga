#!/bin/bash
# teste_netzliste.sh: prüft die fertige Netzliste aus dem Layout, mit jeder Zelle, beiden SRAMs und allen Pads
# Aufruf: bash teste_netzliste.sh npu      (unter 1 Minute)
#         bash teste_netzliste.sh ziffern  (einige Minuten)
T=${1:-npu}
HIER="$(cd "$(dirname "$0")" && pwd)"
REF="$(ls -d ~/.ciel/ciel/sky130/versions/*/sky130A/libs.ref | head -1)"
TMP="$(mktemp -d)"

# Die Netzliste vereinfachen: Füllzellen weglassen, bei den Brücken nur Anschlüsse behalten, die das Modell kennt
python3 - "$HIER/runs/npu2/final/pnl/chip_top.pnl.v" "$TMP/chip.v" <<'PY'
import re, sys
s = open(sys.argv[1]).read()
s = re.sub(r"\n sky130_(?:fd|ef)_sc_hd__(?:fill|decap|tap|ef_decap)\w* [^;]*;", "", s)
def bruecke(m):
    gibt_es = ("VCCHIB", "VCCD", "VSWITCH", "VDDIO") if "vcchib" in m[1] else ("VDDA", "VDDIO", "VSSA", "VSSIO")
    p = [f".{a}({b})" for a, b in re.findall(r"\.(\w+)\(([^)]*)\)", m[3]) if a in gibt_es]
    return f"\n {m[1]} {m[2]} ({', '.join(p)});"
s = re.sub(r"\n (sky130_ef_io__connect_\w+) (\S+)\s*\(([^;]*)\);", bruecke, s)
open(sys.argv[2], "w").write(s)
PY

cd "$HIER/../03_SystemVerilog" || exit 1        # hier liegt testdaten/
sed 's/npu dut (/npu_mit_pads dut (/' test/tb_$T.sv > "$TMP/tb.sv"
echo "+timescale+1ns/1ps" > "$TMP/zeit.f"
iverilog -g2012 -DUSE_POWER_PINS -DFUNCTIONAL -DUNIT_DELAY='#0' -s tb_$T -o "$TMP/chip.vvp" \
    -c "$TMP/zeit.f" "$TMP/chip.v" "$HIER/npu_mit_pads.sv" test/sram_modell.v \
    "$REF/sky130_fd_sc_hd/verilog/primitives.v" "$REF/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v" \
    "$REF/sky130_fd_io/verilog/sky130_fd_io.v" "$REF/sky130_fd_io/verilog/sky130_ef_io.v" "$TMP/tb.sv" 2>&1 | grep -iE 'error|syntax' | head
vvp -n "$TMP/chip.vvp" | grep -v "Reading\|Writing\|finish"      # die SRAMs melden sonst jeden Zugriff
rm -r "$TMP"
