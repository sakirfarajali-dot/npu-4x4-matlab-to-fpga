// npu_chip.sv
// Hülle für den Chip: dieselben Anschlüsse wie npu, aber ohne signed.

module npu_chip (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        schreiben_a,
    input  logic        schreiben_b,
    input  logic [8:0]  schreib_platz,
    input  logic [31:0] zahlen,
    input  logic [9:0]  K,
    input  logic        relu_an,
    input  logic [15:0] faktor,
    input  logic [4:0]  schieben,
    input  logic        start,
    output logic        fertig,
    output logic        fehler,
    input  logic [3:0]  lese_platz,
    output logic [7:0]  ergebnis
);

    npu u_npu (
        .clk(clk), .rst_n(rst_n),
        .schreiben_a(schreiben_a), .schreiben_b(schreiben_b),
        .schreib_platz(schreib_platz), .zahlen(zahlen),
        .K(K), .relu_an(relu_an), .faktor(faktor), .schieben(schieben),
        .start(start), .fertig(fertig), .fehler(fehler),
        .lese_platz(lese_platz), .ergebnis(ergebnis)
    );

endmodule
