// eingabe.sv
// Input Buffer und Weight Buffer. Liest Platz k aus beiden und gibt die Zahlen 2 Takte
// später ans Raster. Wenn nichts gelesen wird, kommen Nullen heraus.

module eingabe (
    input  logic            clk,
    input  logic            rst_n,

    // Füllen: in jedem Takt ein Platz
    input  logic            schreiben_a,        // 1: zahlen kommen in den Input Buffer
    input  logic            schreiben_b,        // 1: zahlen kommen in den Weight Buffer
    input  logic [8:0]      schreib_platz,
    input  logic [3:0][7:0] zahlen,             // 4 Zahlen mit je 8 Bit

    // Lesen
    input  logic            lesen,              // 1: Platz k ist jetzt dran
    input  logic [8:0]      k,
    output logic [3:0][7:0] a_links,
    output logic [3:0][7:0] b_oben
);

    logic [3:0][7:0] a_wort, b_wort;            // kommen aus den Speichern
    logic            gueltig;                   // 1: a_wort und b_wort sind echt

    speicher #(.PLAETZE(512), .BITS(32)) u_input_buffer (
        .clk(clk), .schreiben(schreiben_a), .schreib_platz(schreib_platz), .ein(zahlen),
        .lese_platz(k), .aus(a_wort)
    );

    speicher #(.PLAETZE(512), .BITS(32)) u_weight_buffer (
        .clk(clk), .schreiben(schreiben_b), .schreib_platz(schreib_platz), .ein(zahlen),
        .lese_platz(k), .aus(b_wort)
    );

    // lesen läuft neben den Zahlen her
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            gueltig <= 0;
        else
            gueltig <= lesen;
    end

    // Register hinter dem Speicher. Ohne echte Zahlen gehen Nullen ins Raster.
    always_ff @(posedge clk) begin
        a_links <= gueltig ? a_wort : 0;
        b_oben  <= gueltig ? b_wort : 0;
    end

endmodule
