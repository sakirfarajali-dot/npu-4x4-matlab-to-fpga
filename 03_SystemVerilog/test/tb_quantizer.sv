`timescale 1ns/1ps

module tb_quantizer;

    logic               clk = 0;
    logic signed [31:0] ein;
    logic signed [15:0] faktor;
    logic        [4:0]  schieben;
    logic signed [7:0]  aus;

    int datei, x, f, s, soll;
    int zeilen = 0;

    quantizer dut (.clk(clk), .ein(ein), .faktor(faktor), .schieben(schieben), .aus(aus));

    always #5 clk = ~clk;

    initial begin
        datei = $fopen("testdaten/quantwerte.txt", "r");
        if (datei == 0) $fatal(1, "quantwerte.txt nicht gefunden");

        // eine Zeile = eine Aufgabe: Summe, faktor, schieben, richtiges Ergebnis
        while ($fscanf(datei, "%d %d %d %d", x, f, s, soll) == 4) begin
            ein = x;  faktor = f;  schieben = s;
            @(negedge clk);                  // ein Takt, dann ist das Ergebnis da
            assert (aus === soll) else
                $fatal(1, "Zeile %0d: aus %0d wird %0d, soll = %0d", zeilen+1, x, aus, soll);
            zeilen++;
        end

        $display("%0d Zeilen verglichen, alle gleich", zeilen);
        $finish;
    end

endmodule
