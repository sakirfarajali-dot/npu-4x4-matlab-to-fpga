// mac_array.sv
// 16 Zellen als 4x4-Raster. a läuft nach rechts, b läuft nach unten.

module mac_array (
    input  logic                  clk,
    input  logic                  rst_n,
    input  logic                  clear,
    input  logic                  en,
    input  logic [3:0][7:0]       a_links,   // 4 Zahlen, eine pro Zeile
    input  logic [3:0][7:0]       b_oben,    // 4 Zahlen, eine pro Spalte
    output logic [3:0][3:0][31:0] acc        // 16 Ergebnisse: acc[Zeile][Spalte]
);

    // Drähte zwischen den Zellen, am Rand einer mehr als Zellen
    logic [3:0][4:0][7:0] a_draht;           // a_draht[Zeile][Spalte]
    logic [4:0][3:0][7:0] b_draht;           // b_draht[Zeile][Spalte]

    genvar i, j;
    generate
        // Eingänge am Rand anschließen
        for (i = 0; i < 4; i++) begin : eingang
            assign a_draht[i][0] = a_links[i];
            assign b_draht[0][i] = b_oben[i];
        end

        // 4 Zeilen mal 4 Spalten
        for (i = 0; i < 4; i++) begin : zeile
            for (j = 0; j < 4; j++) begin : spalte
                pe u_pe (
                    .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
                    .a_in (a_draht[i][j]),
                    .b_in (b_draht[i][j]),
                    .a_out(a_draht[i][j+1]),     // zur Zelle rechts
                    .b_out(b_draht[i+1][j]),     // zur Zelle darunter
                    .acc  (acc[i][j])
                );
            end
        end
    endgenerate

endmodule
