// pe.sv
// Eine Zelle im 4x4-Raster: rechnet und gibt a und b an die Nachbarn weiter.

module pe (
    input  logic               clk,
    input  logic               rst_n,
    input  logic               clear,   // 1: alles auf 0
    input  logic               en,      // 0: alles anhalten
    input  logic signed [7:0]  a_in,    // kommt von links
    input  logic signed [7:0]  b_in,    // kommt von oben
    output logic signed [7:0]  a_out,   // geht nach rechts
    output logic signed [7:0]  b_out,   // geht nach unten
    output logic signed [31:0] acc      // Ergebnis bleibt hier liegen
);

    // Rechnen: deine MAC-Einheit
    mac_unit u_mac (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .a(a_in), .b(b_in), .acc(acc)
    );

    // Weitergeben: einen Takt später
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_out <= 0;
            b_out <= 0;
        end else if (clear) begin
            a_out <= 0;
            b_out <= 0;
        end else if (en) begin
            a_out <= a_in;
            b_out <= b_in;
        end
    end

endmodule
