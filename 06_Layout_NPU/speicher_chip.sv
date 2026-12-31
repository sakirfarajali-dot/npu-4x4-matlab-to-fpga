// speicher_chip.sv
// Gleiche Anschlüsse wie speicher.sv. Der große Speicher ist hier ein fertiger SRAM-Block aus Sky130.

module speicher #(
    parameter PLAETZE = 16,                         // Anzahl der Plätze
    parameter BITS    = 8                           // Breite eines Platzes
) (
    input  logic                       clk,
    input  logic                       schreiben,   // 1: ein wird gespeichert
    input  logic [$clog2(PLAETZE)-1:0] schreib_platz,
    input  logic [BITS-1:0]            ein,
    input  logic [$clog2(PLAETZE)-1:0] lese_platz,
    output logic [BITS-1:0]            aus
);

    generate
        if (PLAETZE == 512) begin : gross           // Input Buffer und Weight Buffer
            sky130_sram_2kbyte_1rw1r_32x512_8 sram (
                // Seite 0 schreibt. csb0 und web0 sind an, wenn sie 0 sind.
                .clk0(clk), .csb0(!schreiben), .web0(1'b0), .wmask0(4'b1111),
                .addr0(schreib_platz), .din0(ein), .dout0(),
                // Seite 1 liest
                .clk1(clk), .csb1(1'b0), .addr1(lese_platz), .dout1(aus)
            );
        end else begin : klein                      // Output Buffer, bleibt aus Flipflops
            logic [BITS-1:0] inhalt [0:PLAETZE-1];

            always_ff @(posedge clk) begin
                if (schreiben)
                    inhalt[schreib_platz] <= ein;
                aus <= inhalt[lese_platz];
            end
        end
    endgenerate

endmodule
