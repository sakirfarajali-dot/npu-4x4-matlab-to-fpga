// speicher.sv
// Ein einfacher Speicher. In jedem Takt kann man einen Platz beschreiben und einen lesen.

module speicher #(
    parameter PLAETZE = 16,                         // Anzahl der Plätze
    parameter BITS    = 8                           // Breite eines Platzes
) (
    input  logic                       clk,
    input  logic                       schreiben,   // 1: ein wird gespeichert
    input  logic [$clog2(PLAETZE)-1:0] schreib_platz,
    input  logic [BITS-1:0]            ein,
    input  logic [$clog2(PLAETZE)-1:0] lese_platz,
    output logic [BITS-1:0]            aus          // kommt einen Takt später
);

    logic [BITS-1:0] inhalt [0:PLAETZE-1];

    always_ff @(posedge clk) begin
        if (schreiben)
            inhalt[schreib_platz] <= ein;
        aus <= inhalt[lese_platz];
    end

endmodule
