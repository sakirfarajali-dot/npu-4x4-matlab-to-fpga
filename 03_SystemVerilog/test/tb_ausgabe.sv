`timescale 1ns/1ps

module tb_ausgabe;

    logic               clk = 0;
    logic               rst_n;
    logic [15:0][31:0]  acc;
    logic               holen;
    logic [3:0]         nummer;
    logic               relu_an;
    logic signed [15:0] faktor;
    logic [4:0]         schieben;
    logic signed [7:0]  aus;
    logic [3:0]         platz;
    logic               gueltig;
    logic [3:0]         lese_platz;
    logic signed [7:0]  gelesen;

    int datei, n, r, f, s, x;
    int soll [0:15];                                // die richtigen Ergebnisse
    int anzahl = 0;

    ausgabe dut (
        .clk(clk), .rst_n(rst_n), .acc(acc), .holen(holen), .nummer(nummer),
        .relu_an(relu_an), .faktor(faktor), .schieben(schieben),
        .aus(aus), .platz(platz), .gueltig(gueltig)
    );

    // Output Buffer: 16 Plätze mit je 8 Bit
    speicher #(.PLAETZE(16), .BITS(8)) u_output_buffer (
        .clk(clk), .schreiben(gueltig), .schreib_platz(platz), .ein(aus),
        .lese_platz(lese_platz), .aus(gelesen)
    );

    always #5 clk = ~clk;

    initial begin
        datei = $fopen("testdaten/ausgabewerte.txt", "r");
        if (datei == 0) $fatal(1, "ausgabewerte.txt nicht gefunden");

        // Reset
        rst_n = 0;  holen = 0;  nummer = 0;  acc = 0;  lese_platz = 0;
        relu_an = 0;  faktor = 0;  schieben = 0;
        @(negedge clk);
        assert (gueltig === 0) else $fatal(1, "gueltig ist beim Reset nicht 0");
        rst_n = 1;

        while ($fscanf(datei, "%d %d %d", r, f, s) == 3) begin
            anzahl++;
            relu_an = r;  faktor = f;  schieben = s;

            // 16 Summen und 16 richtige Ergebnisse lesen
            for (int i = 0; i < 16; i++) begin
                n = $fscanf(datei, "%d", x);
                acc[i] = x;
            end
            for (int i = 0; i < 16; i++)
                n = $fscanf(datei, "%d", soll[i]);

            // 16 Takte lang in jedem Takt eine Summe holen
            holen = 1;
            for (int i = 0; i < 16; i++) begin
                nummer = i;
                @(negedge clk);
            end

            // Fertig. Die Summen werden gelöscht wie später vor dem nächsten Block.
            holen = 0;  nummer = 0;  acc = 0;
            repeat (4) @(negedge clk);              // kurz warten

            // Output Buffer auslesen und vergleichen
            for (int i = 0; i < 16; i++) begin
                lese_platz = i;
                @(negedge clk);                     // der Speicher antwortet einen Takt später
                assert (gelesen === soll[i]) else
                    $fatal(1, "Matrix %0d, Platz %0d: %0d statt %0d", anzahl, i, gelesen, soll[i]);
            end
        end

        $display("%0d Matrizen verglichen, alle gleich", anzahl);
        $finish;
    end

endmodule
