// ausgabe.sv
// Holt eine der 16 Summen und macht daraus eine 8-Bit-Zahl.
// Das Ergebnis kommt 2 Takte später, zusammen mit seiner Platznummer.

module ausgabe (
    input  logic               clk,
    input  logic               rst_n,
    input  logic [15:0][31:0]  acc,         // 16 Summen, durchnummeriert von 0 bis 15
    input  logic               holen,       // 1: Summe nummer ist jetzt dran
    input  logic [3:0]         nummer,
    input  logic               relu_an,     // 1: negative Zahlen werden 0
    input  logic signed [15:0] faktor,
    input  logic [4:0]         schieben,
    output logic signed [7:0]  aus,         // Ergebnis
    output logic [3:0]         platz,       // zu dieser Zelle gehört es
    output logic               gueltig      // 1: es ist ein echtes Ergebnis
);

    logic signed [31:0] summe;
    logic signed [31:0] nach_relu;          // Summe nach ReLU
    logic signed [31:0] wert;               // Register vor dem Quantizer
    logic [1:0][3:0]    platz_reg;          // 2 Register für die Platznummer
    logic [1:0]         gueltig_reg;        // 2 Register für das Gültig-Signal

    // Weg der Zahl: auswählen, ReLU, Register, Quantizer (mit noch einem Register)
    assign summe = acc[nummer];

    relu u_relu (.ein(summe), .aus(nach_relu));

    always_ff @(posedge clk)
        wert <= relu_an ? nach_relu : summe;

    quantizer u_quantizer (
        .clk(clk), .ein(wert), .faktor(faktor), .schieben(schieben), .aus(aus)
    );

    // Daneben laufen nummer und holen durch genauso viele Register
    always_ff @(posedge clk)
        platz_reg <= {platz_reg[0], nummer};

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            gueltig_reg <= 0;
        else
            gueltig_reg <= {gueltig_reg[0], holen};
    end

    assign platz   = platz_reg[1];
    assign gueltig = gueltig_reg[1];

endmodule
