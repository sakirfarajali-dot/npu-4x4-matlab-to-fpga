// ausgabe.sv
// Holt eine der 16 Summen und macht daraus eine 8-Bit-Zahl. Das Ergebnis kommt 2 Takte später.

module ausgabe (
    input  logic               clk,
    input  logic [15:0][31:0]  acc,         // 16 Summen, durchnummeriert von 0 bis 15
    input  logic [3:0]         nummer,      // welche Summe ist dran?
    input  logic               relu_an,     // 1: negative Zahlen werden 0
    input  logic signed [15:0] faktor,
    input  logic [4:0]         schieben,
    output logic signed [7:0]  aus
);

    logic signed [31:0] summe;
    logic signed [31:0] nach_relu;          // Summe nach ReLU
    logic signed [31:0] wert;               // Register vor dem Quantizer

    assign summe = acc[nummer];             // 1 aus 16 auswählen

    relu u_relu (.ein(summe), .aus(nach_relu));

    always_comb
        wert = relu_an ? nach_relu : summe;

    quantizer u_quantizer (
        .clk(clk), .ein(wert), .faktor(faktor), .schieben(schieben), .aus(aus)
    );

endmodule
