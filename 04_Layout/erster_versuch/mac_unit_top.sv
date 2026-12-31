// mac_unit_top.sv
// Hülle für LibreLane: gleiche Anschlüsse wie mac_unit, aber ohne "signed".
// Die Bits bleiben gleich, gerechnet wird weiter mit Vorzeichen in mac_unit.

module mac_unit_top (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        clear,
    input  logic        en,
    input  logic [7:0]  a,
    input  logic [7:0]  b,
    output logic [31:0] acc
);

    mac_unit u_mac (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .a(a), .b(b), .acc(acc)
    );

endmodule
