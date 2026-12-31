#!/bin/bash
# alle_tests.sh: startet alle Testbenches und zeigt, welche bestehen

cd "$(dirname "$0")"
mkdir -p bau wellen

for t in mac_unit mac_vergleich relu pe mac_array rechenkern matrizen quantizer ausgabe eingabe controller npu ziffern; do
    if [ ! -f test/tb_$t.sv ]; then
        echo "fehlt   tb_$t"
    elif iverilog -g2012 -s tb_$t -o bau/alle.vvp -c teile.f test/tb_$t.sv npu.sv > bau/alle.log 2>&1 &&
         vvp bau/alle.vvp >> bau/alle.log 2>&1 && ! grep -qE "FATAL|ERROR" bau/alle.log; then
        echo "ok      tb_$t"
    else
        echo "FEHLER  tb_$t"
        grep -E "FATAL|ERROR|error" bau/alle.log | head -3
    fi
done
