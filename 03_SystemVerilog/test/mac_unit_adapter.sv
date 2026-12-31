// mac_unit_adapter.sv
// Gibt der HDL-Coder-Version dieselben Anschlüsse wie meiner mac_unit.

module mac_unit (
    input  logic               clk,
    input  logic               rst_n,
    input  logic               clear,
    input  logic               en,
    input  logic signed [7:0]  a,
    input  logic signed [7:0]  b,
    output logic signed [31:0] acc
);

    mac_unit_hdl u_hdl (
        .clk(clk),
        .reset(~rst_n),         // hier ist der Reset bei 1 aktiv
        .clk_enable(1'b1),      // immer eingeschaltet
        .a(a),
        .b(b),
        .clr(clear),
        .en(en),
        .ce_out(),              // brauchen wir nicht
        .acc_out(acc)
    );

endmodule
