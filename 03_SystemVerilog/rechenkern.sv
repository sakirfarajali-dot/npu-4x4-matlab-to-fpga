// rechenkern.sv
// Raster mit eingebautem Versatz: Man gibt einfach Spalte k von A und Zeile k von B hinein.

module rechenkern (
    input  logic                  clk,
    input  logic                  rst_n,
    input  logic                  clear,
    input  logic                  en,
    input  logic [3:0][7:0]       a_links,
    input  logic [3:0][7:0]       b_oben,
    output logic [3:0][3:0][31:0] acc
);

    logic [3:0][7:0] a_treppe;
    logic [3:0][7:0] b_treppe;

    versatz u_versatz_a (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .ein(a_links), .aus(a_treppe)
    );

    versatz u_versatz_b (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .ein(b_oben), .aus(b_treppe)
    );

    mac_array u_array (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .a_links(a_treppe), .b_oben(b_treppe), .acc(acc)
    );

endmodule
