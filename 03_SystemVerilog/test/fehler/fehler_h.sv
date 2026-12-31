// npu.sv
// Die ganze NPU. Sie rechnet selbst nichts, sondern verbindet nur die fünf Teile.

module npu (
    input  logic               clk,
    input  logic               rst_n,

    // 1. Buffer füllen
    input  logic               schreiben_a,     // 1: zahlen kommen in den Input Buffer
    input  logic               schreiben_b,     // 1: zahlen kommen in den Weight Buffer
    input  logic [9:0]         schreib_platz,
    input  logic [3:0][7:0]    zahlen,

    // 2. Einstellungen, bleiben während eines Blocks gleich
    input  logic [10:0]        K,
    input  logic               relu_an,
    input  logic signed [15:0] faktor,
    input  logic [4:0]         schieben,

    // 3. Rechnen
    input  logic               start,
    output logic               fertig,
    output logic               fehler,

    // 4. Ergebnisse lesen
    input  logic [3:0]         lese_platz,
    output logic signed [7:0]  ergebnis         // kommt einen Takt später
);

    // Drähte zwischen den Teilen
    logic                  clear, lesen, holen, gueltig;
    logic [9:0]            k;
    logic [3:0]            nummer, platz;
    logic [3:0][7:0]       a_links, b_oben;
    logic [3:0][3:0][31:0] acc;
    logic signed [7:0]     aus;

    controller u_controller (
        .clk(clk), .rst_n(rst_n), .start(start), .K(K), .clear(clear),
        .lesen(lesen), .k(k), .holen(holen), .nummer(nummer),
        .fertig(fertig), .fehler(fehler)
    );

    eingabe u_eingabe (
        .clk(clk), .rst_n(rst_n),
        .schreiben_a(schreiben_b), .schreiben_b(schreiben_a),
        .schreib_platz(schreib_platz), .zahlen(zahlen),
        .lesen(lesen), .k(k), .a_links(a_links), .b_oben(b_oben)
    );

    rechenkern u_rechenkern (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(1'b1),
        .a_links(a_links), .b_oben(b_oben), .acc(acc)
    );

    ausgabe u_ausgabe (
        .clk(clk), .rst_n(rst_n), .acc(acc), .holen(holen), .nummer(nummer),
        .relu_an(relu_an), .faktor(faktor), .schieben(schieben),
        .aus(aus), .platz(platz), .gueltig(gueltig)
    );

    speicher #(.PLAETZE(16), .BITS(8)) u_output_buffer (
        .clk(clk), .schreiben(gueltig), .schreib_platz(platz), .ein(aus),
        .lese_platz(lese_platz), .aus(ergebnis)
    );

endmodule
