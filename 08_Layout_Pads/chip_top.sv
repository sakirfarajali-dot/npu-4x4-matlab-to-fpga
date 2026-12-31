// chip_top.sv
// Der ganze Chip: in der Mitte die NPU, aussen herum die Pads.
// 82 Eingaenge + 10 Ausgaenge = 92 Signal-Pads, dazu 16 Strom-Pads.
`include "pads.svh"

module chip_top (
`ifdef USE_POWER_PINS
    inout wire vccd_PAD,    // 1,8 V fuer die Logik
    inout wire vssd_PAD,    // Masse der Logik
    inout wire vddio_PAD,   // 3,3 V fuer die Pads
    inout wire vssio_PAD,   // Masse der Pads
`endif
    inout wire        clk_PAD,
    inout wire        rst_n_PAD,
    inout wire        schreiben_a_PAD,
    inout wire        schreiben_b_PAD,
    inout wire [8:0]  schreib_platz_PAD,
    inout wire [31:0] zahlen_PAD,
    inout wire [9:0]  K_PAD,
    inout wire        relu_an_PAD,
    inout wire [15:0] faktor_PAD,
    inout wire [4:0]  schieben_PAD,
    inout wire        start_PAD,
    inout wire        fertig_PAD,
    inout wire        fehler_PAD,
    inout wire [3:0]  lese_platz_PAD,
    inout wire [7:0]  ergebnis_PAD
);

`ifdef USE_POWER_PINS
    wire vccd, vssd;                                  // Strom im Kern
    wire vddio, vssio;                                // Strom im Pad-Ring
    wire vddio_q, vdda, vssio_q, vssa;  // Hilfsleitungen im Pad-Ring
`endif

    // Leitungen zwischen Pads und NPU
    wire        clk, rst_n, schreiben_a, schreiben_b, relu_an, start, fertig, fehler;
    wire [8:0]  schreib_platz;
    wire [31:0] zahlen;
    wire [9:0]  K;
    wire [15:0] faktor;
    wire [4:0]  schieben;
    wire [3:0]  lese_platz;
    wire [7:0]  ergebnis;

    // ---------- Die NPU in der Mitte ----------
    npu u_npu (
        .clk(clk), .rst_n(rst_n),
        .schreiben_a(schreiben_a), .schreiben_b(schreiben_b),
        .schreib_platz(schreib_platz), .zahlen(zahlen),
        .K(K), .relu_an(relu_an), .faktor(faktor), .schieben(schieben),
        .start(start), .fertig(fertig), .fehler(fehler),
        .lese_platz(lese_platz), .ergebnis(ergebnis)
    );

    // ---------- Signal-Pads ----------
    generate
        if (1) begin : p_clk         `PAD_EIN(pad, clk_PAD, clk) end
        if (1) begin : p_rst_n       `PAD_EIN(pad, rst_n_PAD, rst_n) end
        if (1) begin : p_schreiben_a `PAD_EIN(pad, schreiben_a_PAD, schreiben_a) end
        if (1) begin : p_schreiben_b `PAD_EIN(pad, schreiben_b_PAD, schreiben_b) end
        if (1) begin : p_relu_an     `PAD_EIN(pad, relu_an_PAD, relu_an) end
        if (1) begin : p_start       `PAD_EIN(pad, start_PAD, start) end
        if (1) begin : p_fertig      `PAD_AUS(pad, fertig_PAD, fertig) end
        if (1) begin : p_fehler      `PAD_AUS(pad, fehler_PAD, fehler) end
        for (genvar i = 0; i < 9;  i++) begin : p_schreib_platz `PAD_EIN(pad, schreib_platz_PAD[i], schreib_platz[i]) end
        for (genvar i = 0; i < 32; i++) begin : p_zahlen        `PAD_EIN(pad, zahlen_PAD[i], zahlen[i]) end
        for (genvar i = 0; i < 10; i++) begin : p_K             `PAD_EIN(pad, K_PAD[i], K[i]) end
        for (genvar i = 0; i < 16; i++) begin : p_faktor        `PAD_EIN(pad, faktor_PAD[i], faktor[i]) end
        for (genvar i = 0; i < 5;  i++) begin : p_schieben      `PAD_EIN(pad, schieben_PAD[i], schieben[i]) end
        for (genvar i = 0; i < 4;  i++) begin : p_lese_platz    `PAD_EIN(pad, lese_platz_PAD[i], lese_platz[i]) end
        for (genvar i = 0; i < 8;  i++) begin : p_ergebnis      `PAD_AUS(pad, ergebnis_PAD[i], ergebnis[i]) end
    endgenerate

    // ---------- Strom-Pads: auf jeder der 4 Seiten eins von jeder Sorte ----------
    generate
        for (genvar i = 0; i < 4; i++) begin : p_strom
            (* keep *) sky130_ef_io__vccd_lvc_clamped_pad vccd_pad (
                `ifdef USE_POWER_PINS
                .VCCD_PAD(vccd_PAD),
                `endif
                `PAD_STROM
                .AMUXBUS_A(), .AMUXBUS_B() );
            (* keep *) sky130_ef_io__vssd_lvc_clamped_pad vssd_pad (
                `ifdef USE_POWER_PINS
                .VSSD_PAD(vssd_PAD),
                `endif
                `PAD_STROM
                .AMUXBUS_A(), .AMUXBUS_B() );
            (* keep *) sky130_ef_io__vddio_hvc_clamped_pad vddio_pad (
                `ifdef USE_POWER_PINS
                .VDDIO_PAD(vddio_PAD),
                `endif
                `PAD_STROM
                .AMUXBUS_A(), .AMUXBUS_B() );
            (* keep *) sky130_ef_io__vssio_hvc_clamped_pad vssio_pad (
                `ifdef USE_POWER_PINS
                .VSSIO_PAD(vssio_PAD),
                `endif
                `PAD_STROM
                .AMUXBUS_A(), .AMUXBUS_B() );
            // Zwei schmale Stuecke, die Leitungen im Ring verbinden:
            // VCCHIB mit VCCD, VSWITCH mit VDDIO / VDDA mit VDDIO, VSSA mit VSSIO
            (* keep *) sky130_ef_io__connect_vcchib_vccd_and_vswitch_vddio_slice_20um bruecke_1 (
                `ifdef USE_POWER_PINS
                .VCCHIB(vccd), .VCCD(vccd), .VSWITCH(vddio), .VDDIO(vddio)
                `endif
                );
            (* keep *) sky130_ef_io__connect_vdda_vddio_and_vssa_vssio_slice_20um bruecke_2 (
                `ifdef USE_POWER_PINS
                .VDDA(vdda), .VDDIO(vddio), .VSSA(vssa), .VSSIO(vssio)
                `endif
                );
        end
    endgenerate
endmodule
