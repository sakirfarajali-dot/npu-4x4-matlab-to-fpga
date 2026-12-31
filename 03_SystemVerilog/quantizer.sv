// quantizer.sv
// Macht aus einer 32-Bit-Summe eine 8-Bit-Zahl: aus = ein * faktor / 2^schieben, gerundet.
// Vor dem Register: malnehmen und Hälfte dazu. Danach: schieben und begrenzen.

module quantizer (
    input  logic               clk,
    input  logic signed [31:0] ein,
    input  logic signed [15:0] faktor,      // immer positiv
    input  logic        [4:0]  schieben,    // so viele Bits fallen weg
    output logic signed [7:0]  aus          // kommt einen Takt später
);

    logic signed [47:0] haelfte;
    logic signed [47:0] gerundet;           // das Register in der Mitte
    logic signed [47:0] y;

    assign haelfte = 48'sd1 <<< (schieben - 1);

    always_ff @(posedge clk)
        gerundet <= ein * faktor + haelfte;

    assign y = gerundet >>> schieben;

    // begrenzen auf -128 bis 127
    assign aus = (y >  127) ?  127 :
                 (y < -128) ? -128 : y[7:0];

endmodule
