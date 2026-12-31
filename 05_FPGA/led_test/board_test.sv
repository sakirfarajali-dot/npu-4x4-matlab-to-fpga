// board_test.sv
// Der erste Test auf dem Basys 3: Die 4 Schalter rechts wählen eine Ziffer, eine LED blinkt.

module board_test (
    input  logic        clk,                // 100 MHz vom Board
    input  logic [3:0]  sw,                 // Schalter
    output logic [15:0] led,
    output logic [6:0]  seg,                // die 7 Striche
    output logic [3:0]  an                  // welche der 4 Stellen leuchtet: 0 ist an
);

    // Nach 50 Millionen Takten ist eine halbe Sekunde vorbei
    logic [25:0] zaehler = 0;
    logic        blinker = 0;

    always_ff @(posedge clk) begin
        if (zaehler == 50_000_000 - 1) begin
            zaehler <= 0;
            blinker <= !blinker;
        end else begin
            zaehler <= zaehler + 1;
        end
    end

    siebensegment u_anzeige (.ziffer(sw), .seg(seg));

    assign an  = 4'b1110;                   // nur die Stelle ganz rechts
    assign led = {blinker, 11'b0, sw};

endmodule
