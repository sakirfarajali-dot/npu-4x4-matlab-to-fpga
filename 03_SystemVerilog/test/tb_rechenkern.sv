`timescale 1ns/1ps

module tb_rechenkern;

    logic                  clk = 0;
    logic                  rst_n, clear, en;
    logic [3:0][7:0]       a_links, b_oben;
    logic [3:0][3:0][31:0] acc;

    // Beispiel aus Kapitel 5
    int A [0:3][0:1] = '{'{1,2}, '{3,4}, '{5,6}, '{7,8}};
    int B [0:1][0:3] = '{'{1,2,3,4}, '{2,3,4,5}};
    int C [0:3][0:3] = '{'{5,8,11,14}, '{11,18,25,32}, '{17,28,39,50}, '{23,38,53,68}};
    int k;
    logic [3:0][31:0] z;                 // eine Ergebniszeile

    rechenkern dut (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .a_links(a_links), .b_oben(b_oben), .acc(acc)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("wellen/rechenkern.vcd");
        $dumpvars(0, tb_rechenkern);

        // Reset
        rst_n = 0;  clear = 0;  en = 0;  a_links = 0;  b_oben = 0;
        @(negedge clk);
        rst_n = 1;  en = 1;

        // Versatz: Zeile n und Spalte n starten n Takte später
        for (int takt = 0; takt < 8; takt++) begin
            for (int n = 0; n < 4; n++) begin
                k = takt;
                a_links[n] = (k >= 0 && k < 2) ? A[n][k] : 0;
                b_oben[n]  = (k >= 0 && k < 2) ? B[k][n] : 0;
            end
            @(negedge clk);
        end

        // Ergebnis zeigen und prüfen
        for (int i = 0; i < 4; i++) begin
            z = acc[i];
            $display("%4d %4d %4d %4d", $signed(z[0]), $signed(z[1]), $signed(z[2]), $signed(z[3]));
        end
        for (int i = 0; i < 4; i++) begin
            z = acc[i];
            for (int j = 0; j < 4; j++)
                assert ($signed(z[j]) === C[i][j]) else
                    $fatal(1, "Zeile %0d, Spalte %0d: %0d statt %0d", i+1, j+1, $signed(z[j]), C[i][j]);
        end

        $display("Alle 16 Ergebnisse richtig");
        $finish;
    end

endmodule
