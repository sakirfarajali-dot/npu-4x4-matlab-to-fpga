# chip_top_bau.sdc - wie chip_top.sdc, aber beim Bauen mit 0,5 ns Reserve an den Eingaengen
set periode $::env(CLOCK_PERIOD)
create_clock -name clk -period $periode [get_ports clk_PAD]
set_clock_uncertainty 0.25 [get_clocks clk]
set_input_transition 1.0 [get_ports clk_PAD]

set ein [get_ports {rst_n_PAD schreiben_a_PAD schreiben_b_PAD schreib_platz_PAD[*] zahlen_PAD[*] \
                    K_PAD[*] relu_an_PAD faktor_PAD[*] schieben_PAD[*] start_PAD lese_platz_PAD[*]}]
set aus [get_ports {fertig_PAD fehler_PAD ergebnis_PAD[*]}]

# Eingaenge kommen 2 bis 5 ns nach der Taktflanke an, Ausgaenge muessen 5 ns vor der naechsten da sein
set_input_delay  -min 1.5 -clock clk $ein
set_input_delay  -max 5 -clock clk $ein
set_input_transition 1.0 $ein
set_output_delay -min 0 -clock clk $aus
set_output_delay -max 5 -clock clk $aus
set_load 10 $aus

set_max_fanout $::env(MAX_FANOUT_CONSTRAINT) [current_design]
set_timing_derate -early [expr 1 - $::env(TIME_DERATING_CONSTRAINT) / 100.0]
set_timing_derate -late  [expr 1 + $::env(TIME_DERATING_CONSTRAINT) / 100.0]
if { [info exists ::env(OPENLANE_SDC_IDEAL_CLOCKS)] && $::env(OPENLANE_SDC_IDEAL_CLOCKS) } {
    unset_propagated_clock [all_clocks]
} else {
    set_propagated_clock [all_clocks]
}
