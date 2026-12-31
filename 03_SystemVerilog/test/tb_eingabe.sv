`timescale 1ns/1ps

module tb_eingabe;

    logic                  clk = 0;
    logic                  rst_n, clear;
    logic                  schreiben_a, schreiben_b;
    logic [8:0]            schreib_platz;
    logic [3:0][7:0]       zahlen;
    logic                  lesen;
    logic [8:0]            k;
    logic [3:0][7:0]       a_links, b_oben;
    logic [3:0][3:0][31:0] acc;

    int datei, n, K;
    int anzahl = 0;
    int a [0:3], b [0:3], c [0:3];              // eine Zeile aus der Datei
    logic [3:0][31:0] z;                        // eine Ergebniszeile

    eingabe dut (
        .clk(clk), .rst_n(rst_n),
        .schreiben_a(schreiben_a), .schreiben_b(schreiben_b),
        .schreib_platz(schreib_platz), .zahlen(zahlen),
        .lesen(lesen), .k(k), .a_links(a_links), .b_oben(b_oben)
    );

    rechenkern u_kern (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(1'b1),
        .a_links(a_links), .b_oben(b_oben), .acc(acc)
    );

    always #5 clk = ~clk;

    initial begin
        datei = $fopen("testdaten/matrizen.txt", "r");
        if (datei == 0) $fatal(1, "matrizen.txt nicht gefunden");

        // Reset
        rst_n = 0;  clear = 0;  lesen = 0;  k = 0;
        schreiben_a = 0;  schreiben_b = 0;  schreib_platz = 0;  zahlen = 0;
        @(negedge clk);
        rst_n = 1;

        while ($fscanf(datei, "%d", K) == 1) begin
            anzahl++;

            // Beide Buffer füllen
            for (int p = 0; p < K; p++) begin
                n = $fscanf(datei, "%d %d %d %d %d %d %d %d",
                            a[0], a[1], a[2], a[3], b[0], b[1], b[2], b[3]);
                schreib_platz = p;
                for (int i = 0; i < 4; i++) zahlen[i] = a[i];
                schreiben_a = 1;  @(negedge clk);  schreiben_a = 0;
                for (int i = 0; i < 4; i++) zahlen[i] = b[i];
                schreiben_b = 1;  @(negedge clk);  schreiben_b = 0;
            end

            // Alte Summen löschen
            clear = 1;  @(negedge clk);  clear = 0;

            // K Takte lang lesen
            lesen = 1;
            for (int p = 0; p < K; p++) begin
                k = p;
                @(negedge clk);
            end
            lesen = 0;

            // 2 Takte für Speicher und Register, 6 Takte bis zur letzten Zelle
            repeat (2 + 6) @(negedge clk);

            // 16 Summen vergleichen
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
