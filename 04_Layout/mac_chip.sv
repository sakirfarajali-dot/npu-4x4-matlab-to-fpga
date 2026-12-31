// mac_chip.sv
// Hülle für den Chip: dieselben Anschlüsse wie mac_unit, aber ohne signed.

module mac_chip (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        clear,
    input  logic        en,
    input  logic [7:0]  a,
    input  logic [7:0]  b,
    output logic [31:0] acc
);

    mac_unit u_mac (
        .clk(clk),
        .rst_n(rst_n),
        .clear(clear),
        .en(en),
        .a(a),
        .b(b),
        .acc(acc)
    );

endmodule
