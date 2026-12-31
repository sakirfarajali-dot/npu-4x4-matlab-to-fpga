module mac_unit (
    input  logic               clk,     // Takt
    input  logic               rst_n,   // Reset, aktiv bei 0
    input  logic               clear,   // 1: Summe auf 0 setzen
    input  logic               en,      // 1: in diesem Takt rechnen
    input  logic signed [7:0]  a,       // Eingabe
    input  logic signed [7:0]  b,       // Gewicht
    output logic signed [31:0] acc      // Akkumulator
);

    logic signed [15:0] product;

    assign product = a * b;             // Produkt

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            acc <= 0;                   // Reset: Summe ist 0
        else if (clear)
            acc <= 0;                   // Startwert: S0 = 0
        else if (en)
            acc <= acc + product;       // neue Summe = alte Summe + Produkt
    end

endmodule