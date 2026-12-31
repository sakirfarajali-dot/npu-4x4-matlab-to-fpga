// npu_mit_pads.sv
// Nur fuer die Simulation: sieht von aussen aus wie npu, innen steckt aber der ganze Chip mit Pads.
// So koennen tb_npu und tb_ziffern den Chip testen, ohne dass man sie umschreiben muss.
`timescale 1ns/1ps

module npu_mit_pads (
    input  logic        clk, rst_n, schreiben_a, schreiben_b,
    input  logic [8:0]  schreib_platz,
    input  logic [31:0] zahlen,
    input  logic [9:0]  K,
    input  logic        relu_an,
    input  logic [15:0] faktor,
    input  logic [4:0]  schieben,
    input  logic        start,
    output logic        fertig, fehler,
    input  logic [3:0]  lese_platz,
    output logic [7:0]  ergebnis
);
    wire vccd = 1, vssd = 0, vddio = 1, vssio = 0;     // Strom einschalten

    wire w_clk = clk, w_rst_n = rst_n, w_a = schreiben_a, w_b = schreiben_b, w_relu = relu_an, w_start = start;
    wire [8:0]  w_platz  = schreib_platz;
    wire [31:0] w_zahlen = zahlen;
    wire [9:0]  w_K      = K;
    wire [15:0] w_faktor = faktor;
    wire [4:0]  w_schieb = schieben;
    wire [3:0]  w_lese   = lese_platz;
    wire        w_fertig, w_fehler;
    wire [7:0]  w_erg;
    assign fertig = w_fertig;
    assign fehler = w_fehler;
    assign ergebnis = w_erg;

    chip_top chip (
        .vccd_PAD(vccd), .vssd_PAD(vssd), .vddio_PAD(vddio), .vssio_PAD(vssio),
        .clk_PAD(w_clk), .rst_n_PAD(w_rst_n), .schreiben_a_PAD(w_a), .schreiben_b_PAD(w_b),
        .schreib_platz_PAD(w_platz), .zahlen_PAD(w_zahlen), .K_PAD(w_K), .relu_an_PAD(w_relu),
        .faktor_PAD(w_faktor), .schieben_PAD(w_schieb), .start_PAD(w_start),
        .fertig_PAD(w_fertig), .fehler_PAD(w_fehler), .lese_platz_PAD(w_lese), .ergebnis_PAD(w_erg)
    );

    // Icarus leitet die 3,3 V im Modell des VDDIO-Pads nicht weiter (tran bleibt z).
    // Deshalb wird die Ringleitung hier direkt eingeschaltet. Ob sie richtig angeschlossen ist, prueft LVS.
    assign chip.vddio = 1'b1;
endmodule
