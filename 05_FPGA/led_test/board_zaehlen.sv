// board_zaehlen.sv
// Lösung zur Aufgabe: Die Anzeige zählt im Sekundentakt von 0 bis 9, die LED ganz links blinkt.

module board_zaehlen #(
    parameter HALBE_SEKUNDE = 50_000_000    // Takte bei 100 MHz, in der Simulation kleiner
) (
    input  logic        clk,                // 100 MHz vom Board
    input  logic [3:0]  sw,                 // Schalter
    output logic [15:0] led,
    output logic [6:0]  seg,                // die 7 Striche
    output logic [3:0]  an                  // welche der 4 Stellen leuchtet: 0 ist an
);

    logic [25:0] zaehler = 0;
    logic        blinker = 0;
    logic [3:0]  ziffer  = 0;

    always_ff @(posedge clk) begin
        if (zaehler == HALBE_SEKUNDE - 1) begin
            zaehler <= 0;
            blinker <= !blinker;
            if (blinker)                    // LED geht aus: eine ganze Sekunde ist vorbei
                ziffer <= (ziffer == 9) ? 0 : ziffer + 1;
        end else begin
            zaehler <= zaehler + 1;
        end
    end

    siebensegment u_anzeige (.ziffer(ziffer), .seg(seg));

    assign an  = 4'b1110;                   // nur die Stelle ganz rechts
    assign led = {blinker, 11'b0, sw};

endmodule
