// quantizer.sv
// Macht aus einer 32-Bit-Summe eine 8-Bit-Zahl: aus = ein * faktor / 2^schieben, gerundet.

module quantizer (
    input  logic signed [31:0] ein,
    input  logic signed [15:0] faktor,      // immer positiv
    input  logic        [4:0]  schieben,    // so viele Bits fallen weg
    output logic signed [7:0]  aus
);

    logic signed [47:0] produkt;            // 32 + 16 = 48 Bit
    logic signed [47:0] haelfte;
    logic signed [47:0] y;

    assign produkt = ein * faktor;
    assign haelfte = 48'sd1 <<< (schieben - 1);
    assign y       = (produkt + haelfte) >> schieben;

    // begrenzen auf -128 bis 127
    assign aus = (y >  127) ?  127 :
                 (y < -128) ? -128 : y[7:0];

endmodule
