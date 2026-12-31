`timescale 1ns/1ps
// tb_kabel.sv
// Spielt das USB-Kabel zwischen MATLAB und dem Board: schickt die Bytes aus senden.txt
// und schreibt die Antworten in antwort.txt. Verglichen wird erst in MATLAB.

module tb_kabel;

    localparam int BIT = 8;                             // Takte pro Bit

    logic        clk = 0, btnC = 0, rx = 1, tx;
    logic [15:0] led;
    logic [6:0]  seg;
    logic [3:0]  an;
    logic [7:0]  e;
    string       ordner;
    int          ein, aus, n, anzahl, laenge, zahl;
    int          empfangen = 0;

    npu_board #(.TAKTE_PRO_BIT(BIT), .PAUSE_BITS(12)) dut (.*);

    always #5 clk = ~clk;                               // 100 MHz

    // Vom Board zum Mac
    initial forever begin
        @(negedge tx);
        #(BIT * 60);
        for (int i = 0; i < 8; i++) begin e[i] = tx; #(BIT * 40); end
        $fdisplay(aus, "%0d", e);
        empfangen++;
    end

    // Vom Mac zum Board
    initial begin
        if (!$value$plusargs("ordner=%s", ordner)) $fatal(1, "+ordner fehlt");
        ein = $fopen({ordner, "/senden.txt"}, "r");
        aus = $fopen({ordner, "/antwort.txt"}, "w");
        if (ein == 0 || aus == 0) $fatal(1, "Dateien nicht gefunden");
        btnC = 1; #500; btnC = 0; #500;

        while ($fscanf(ein, "%d %d", anzahl, laenge) == 2) begin
            empfangen = 0;
            for (int j = 0; j < anzahl; j++) begin
                n = $fscanf(ein, "%d", zahl);
                rx = 0; #(BIT * 40);
                for (int i = 0; i < 8; i++) begin rx = zahl[i]; #(BIT * 40); end
                rx = 1; #(BIT * 40);
            end
            for (int i = 0; i < 100000 && empfangen < laenge; i++) #100;
            #(BIT * 100);
            if (empfangen != laenge) $fatal(1, "%0d statt %0d Bytes Antwort", empfangen, laenge);
        end
        $fclose(aus);
        $finish;
    end

endmodule
