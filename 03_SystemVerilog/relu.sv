// relu.sv
// Macht jede negative Zahl zu 0. Alle anderen bleiben gleich.

module relu (
    input  logic signed [31:0] ein,
    output logic signed [31:0] aus
);

    assign aus = (ein < 0) ? 0 : ein;   // negativ: 0, sonst unverändert

endmodule
