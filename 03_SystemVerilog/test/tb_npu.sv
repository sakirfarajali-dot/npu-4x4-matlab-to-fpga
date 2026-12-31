`timescale 1ns/1ps

module tb_npu;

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

    int datei, n, paare, bloecke, r, f, s, soll;
    int z [0:3];                                    // 4 Zahlen aus der Datei
    int schicht = 0;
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

    // Liest K Zeilen aus der Datei und schreibt sie in einen der beiden Buffer
    task fuelle(input logic gewichte);
        for (int p = 0; p < paare; p++) begin
            n = $fscanf(datei, "%d %d %d %d", z[0], z[1], z[2], z[3]);
            for (int i = 0; i < 4; i++) zahlen[i] = z[i];
            schreib_platz = p;
            schreiben_a   = !gewichte;
            schreiben_b   = gewichte;
            @(negedge clk);
        end
        schreiben_a = 0;
        schreiben_b = 0;
    endtask

    initial begin
        datei = $fopen("testdaten/netz.txt", "r");
        if (datei == 0) $fatal(1, "netz.txt nicht gefunden");

        // Reset
        rst_n = 0;  start = 0;  K = 0;  relu_an = 0;  faktor = 0;  schieben = 0;
        schreiben_a = 0;  schreiben_b = 0;  schreib_platz = 0;  zahlen = 0;  lese_platz = 0;
        @(negedge clk);
        rst_n = 1;

        // Deine Absicherung: K = 0 und K = 513 müssen abgelehnt werden
        for (int v = 0; v < 2; v++) begin
            K = (v == 0) ? 0 : 513;
            start = 1;
            @(negedge clk);
            start = 0;
            K = 16;                                 // K stimmt wieder, trotzdem darf nichts laufen
            repeat (50) begin
                assert (fehler === 1 && fertig === 0) else $fatal(1, "Falsches K wurde nicht abgelehnt");
                @(negedge clk);
            end
        end

        // Eine Schicht nach der anderen
        while ($fscanf(datei, "%d %d %d %d %d", paare, bloecke, r, f, s) == 5) begin
            schicht++;
            K = paare;  relu_an = r;  faktor = f;  schieben = s;
            fuelle(0);                              // Eingaben: einmal pro Schicht

            for (int b = 1; b <= bloecke; b++) begin
                fuelle(1);                          // Gewichte: für jeden Block neu

                start = 1;
                @(negedge clk);
                start = 0;
                while (!fertig) @(negedge clk);     // warten, bis der Block fertig ist
                @(negedge clk);

                // 16 Ergebnisse lesen und vergleichen
                for (int i = 0; i < 16; i++) begin
                    n = $fscanf(datei, "%d", soll);
                    lese_platz = i;
                    @(negedge clk);
                    assert (ergebnis === soll) else
                        $fatal(1, "Schicht %0d, Block %0d, Platz %0d: %0d statt %0d",
                               schicht, b, i, ergebnis, soll);
                    richtig++;
                end
            end
            $display("Schicht %0d: K = %0d, %0d Ergebnisse gleich", schicht, paare, 16 * bloecke);
        end

        $display("%0d Ergebnisse verglichen, alle gleich", richtig);
        $finish;
    end

    // Wachhund: bricht ab, falls fertig nie kommt
    initial begin
        repeat (100000) @(negedge clk);
        $fatal(1, "Zeit abgelaufen, fertig kam nicht");
    end

endmodule
