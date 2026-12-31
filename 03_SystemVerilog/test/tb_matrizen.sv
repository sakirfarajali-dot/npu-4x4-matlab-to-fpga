`timescale 1ns/1ps

module tb_matrizen;

    logic                  clk = 0;
    logic                  rst_n, clear, en;
    logic [3:0][7:0]       a_links, b_oben;
    logic [3:0][3:0][31:0] acc;

    int datei, n, K;
    int anzahl = 0;
    int a [0:3], b [0:3], c [0:3];       // eine Zeile aus der Datei
    logic [3:0][31:0] z;                 // eine Ergebniszeile

    rechenkern dut (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .a_links(a_links), .b_oben(b_oben), .acc(acc)
    );

    always #5 clk = ~clk;

    initial begin
        // Datei aus MATLAB öffnen
        datei = $fopen("testdaten/matrizen.txt", "r");
        if (datei == 0) $fatal(1, "matrizen.txt nicht gefunden");

        // Reset
        rst_n = 0;  clear = 0;  en = 0;  a_links = 0;  b_oben = 0;
        @(negedge clk);
        rst_n = 1;  en = 1;

        while ($fscanf(datei, "%d", K) == 1) begin
            anzahl++;

            // Alte Summen löschen
            clear = 1;
            @(negedge clk);
            clear = 0;

            // K Takte lang Zahlen hineingeben
            for (int k = 0; k < K; k++) begin
                n = $fscanf(datei, "%d %d %d %d %d %d %d %d",
                            a[0], a[1], a[2], a[3], b[0], b[1], b[2], b[3]);
                for (int i = 0; i < 4; i++) begin
                    a_links[i] = a[i];
                    b_oben[i]  = b[i];
                end
                @(negedge clk);
            end

            // 6 Takte warten, bis die letzte Zelle fertig ist
            a_links = 0;  b_oben = 0;
            repeat (6) @(negedge clk);

            // 16 Ergebnisse vergleichen
            for (int i = 0; i < 4; i++) begin
                n = $fscanf(datei, "%d %d %d %d", c[0], c[1], c[2], c[3]);
                z = acc[i];
                for (int j = 0; j < 4; j++)
                    assert ($signed(z[j]) === c[j]) else
                        $fatal(1, "Matrix %0d, Zeile %0d, Spalte %0d: %0d statt %0d",
                               anzahl, i+1, j+1, $signed(z[j]), c[j]);
            end
        end

        $display("%0d Matrizen verglichen, alle gleich", anzahl);
        $finish;
    end

endmodule
