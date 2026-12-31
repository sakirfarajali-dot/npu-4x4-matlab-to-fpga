// siebensegment.sv
// Zeigt eine Ziffer von 0 bis 9 auf einer Anzeige mit 7 Leuchtstrichen.

module siebensegment (
    input  logic [3:0] ziffer,
    output logic [6:0] seg                  // beim Basys 3 leuchtet ein Strich, wenn sein Bit 0 ist
);

    //      0
    //     ---
    //  5 |   | 1
    //     -6-
    //  4 |   | 2
    //     ---
    //      3
    always_comb begin
        case (ziffer)                       // Strich 6543210
            0:       seg = 7'b1000000;
            1:       seg = 7'b1111001;
            2:       seg = 7'b0100100;
            3:       seg = 7'b0110000;
            4:       seg = 7'b0011001;
            5:       seg = 7'b0010010;
            6:       seg = 7'b0000010;
            7:       seg = 7'b1111000;
            8:       seg = 7'b0000000;
            9:       seg = 7'b0010000;
            default: seg = 7'b0111111;      // nur der Strich in der Mitte: keine Ziffer
        endcase
    end

endmodule
