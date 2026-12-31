`timescale 1ns/1ps

// Deine NPU erkennt echte Ziffern, immer 4 Bilder zusammen.
module tb_ziffern;

    logic               clk = 0;
    logic               rst_n;
    logic               schreiben_a, schreiben_b;
    logic [8:0]         schreib_platz;
    logic [3:0][7:0]    zahlen;
    logic [9:0]         K;
    logic               relu_an;
    logic signed [15:0] faktor;
    logic [4:0]         schieben;
    logic               start, fertig, fehler;
    logic [3:0]         lese_platz;
    logic signed [7:0]  ergebnis;

    // Das Netz: 2 Schichten, höchstens 8 Blöcke, höchstens 512 Plätze
    int                 paare [0:1], bloecke [0:1], r [0:1], f [0:1], s [0:1];
    logic [3:0][7:0]    gewichte [0:8191];          // Adresse: Schicht * 4096 + Block * 512 + Platz
    logic [3:0][7:0]    eingabe_4 [0:511];          // 4 Bilder: Platz k enthält Zahl k von jedem Bild
    logic signed [7:0]  y [0:127];                  // Ergebnisse: Neuron * 4 + Bild

    int netz, bilder, n, soll, ziffer, groesste;
    int z [0:3];
    int takte   = 0;                                // zählt nur, solange die NPU arbeitet
    int anzahl  = 0;
    int richtig = 0;

    npu dut (
        .clk(clk), .rst_n(rst_n),
        .schreiben_a(schreiben_a), .schreiben_b(schreiben_b),
        .schreib_platz(schreib_platz), .zahlen(zahlen),
        .K(K), .relu_an(relu_an), .faktor(faktor), .schieben(schieben),
        .start(start), .fertig(fertig), .fehler(fehler),
        .lese_platz(lese_platz), .ergebnis(ergebnis)
    );

    always #5 clk = ~clk;
    always @(posedge clk) takte++;

    // Schreibt die Gewichte eines Blocks in den Weight Buffer
    task lade_gewichte(input int schicht, input int block);
        for (int p = 0; p < paare[schicht]; p++) begin
            schreib_platz = p;
            zahlen        = gewichte[schicht * 4096 + block * 512 + p];
            schreiben_b   = 1;
            @(negedge clk);
        end
        schreiben_b = 0;
    endtask

    // Liest die 16 Ergebnisse eines Blocks aus dem Output Buffer
    task lies_ergebnisse(input int block);
        for (int i = 0; i < 16; i++) begin
            lese_platz = i;
            @(negedge clk);
            y[(4 * block + i % 4) * 4 + i / 4] = ergebnis;      // Spalte = Neuron, Zeile = Bild
        end
    endtask

    // Rechnet eine ganze Schicht, mit deinem schnellen Laden
    task rechne_schicht(input int schicht);
        K = paare[schicht];  relu_an = r[schicht];  faktor = f[schicht];  schieben = s[schicht];

        for (int p = 0; p < paare[schicht]; p++) begin
            schreib_platz = p;
            zahlen        = eingabe_4[p];
            schreiben_a   = 1;
            @(negedge clk);
        end
        schreiben_a = 0;
        lade_gewichte(schicht, 0);

        for (int b = 0; b < bloecke[schicht]; b++) begin
            start = 1;
            @(negedge clk);
            start = 0;
            fork                                    // diese drei Dinge laufen gleichzeitig
                while (!fertig) @(negedge clk);
                begin                               // nächste Gewichte, einen Takt hinter dem Lesen
                    @(negedge clk);
                    if (b + 1 < bloecke[schicht]) lade_gewichte(schicht, b + 1);
                end
                if (b > 0) lies_ergebnisse(b - 1);  // Ergebnisse vom Block davor
            join
            @(negedge clk);
        end
        lies_ergebnisse(bloecke[schicht] - 1);
    endtask

    initial begin
        // Das Netz lesen
        netz   = $fopen("testdaten/gewichte.txt", "r");
        bilder = $fopen("testdaten/bilder.txt", "r");
        if (netz == 0 || bilder == 0) $fatal(1, "gewichte.txt oder bilder.txt nicht gefunden");
        for (int i = 0; i < 2; i++) begin
            n = $fscanf(netz, "%d %d %d %d %d", paare[i], bloecke[i], r[i], f[i], s[i]);
            for (int b = 0; b < bloecke[i]; b++)
                for (int p = 0; p < paare[i]; p++) begin
                    n = $fscanf(netz, "%d %d %d %d", z[0], z[1], z[2], z[3]);
                    gewichte[i * 4096 + b * 512 + p] = {z[3][7:0], z[2][7:0], z[1][7:0], z[0][7:0]};
                end
        end

        // Reset
        rst_n = 0;  start = 0;  K = 0;  relu_an = 0;  faktor = 0;  schieben = 0;
        schreiben_a = 0;  schreiben_b = 0;  schreib_platz = 0;  zahlen = 0;  lese_platz = 0;
        @(negedge clk);
        rst_n = 1;
        takte = 0;

        // Immer 4 Bilder zusammen
        while ($fscanf(bilder, "%d %d %d %d", z[0], z[1], z[2], z[3]) == 4) begin
            eingabe_4[0] = {z[3][7:0], z[2][7:0], z[1][7:0], z[0][7:0]};
            for (int p = 1; p < paare[0]; p++) begin
                n = $fscanf(bilder, "%d %d %d %d", z[0], z[1], z[2], z[3]);
                eingabe_4[p] = {z[3][7:0], z[2][7:0], z[1][7:0], z[0][7:0]};
            end

            rechne_schicht(0);
            for (int p = 0; p < paare[1]; p++)      // Ergebnisse von Schicht 1 = Eingaben von Schicht 2
                eingabe_4[p] = {y[4*p+3], y[4*p+2], y[4*p+1], y[4*p]};
            rechne_schicht(1);

            // Alle 10 Ausgänge mit MATLAB vergleichen
            for (int i = 0; i < 40; i++) begin
                n = $fscanf(bilder, "%d", soll);
                assert (y[i] === soll) else
                    $fatal(1, "Bild %0d, Ausgang %0d: %0d statt %0d", anzahl + i % 4 + 1, i / 4, y[i], soll);
            end

            // Die größte der 10 Zahlen gewinnt
            for (int b = 0; b < 4; b++) begin
                n = $fscanf(bilder, "%d", soll);
                ziffer   = 0;
                groesste = y[b];
                for (int i = 1; i < 10; i++)
                    if (y[4*i + b] > groesste) begin
                        ziffer   = i;
                        groesste = y[4*i + b];
                    end
                anzahl++;
                if (ziffer == soll) richtig++;
                else                $display("Bild %0d: NPU sagt %0d, richtig ist %0d", anzahl, ziffer, soll);
            end
        end

        $display("%0d Bilder: alle Ausgaenge wie in MATLAB, %0d Ziffern richtig erkannt", anzahl, richtig);
        $display("%0d Takte pro Bild", takte / anzahl);
        $finish;
    end

endmodule
