`timescale 1ns/1ps

module tb_mac_vergleich;

    logic               clk = 0;
    logic               rst_n, clear, en;
    logic signed [7:0]  a, b;
    logic signed [31:0] acc;

    int datei, a_wert, b_wert, soll;    // soll = Summe aus MATLAB
    int zeilen = 0;

    mac_unit dut (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .a(a), .b(b), .acc(acc)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("wellen/vergleich.vcd");
        $dumpvars(0, tb_mac_vergleich);

        // Datei aus MATLAB öffnen
        datei = $fopen("testdaten/testwerte.txt", "r");
        if (datei == 0) $fatal(1, "testwerte.txt nicht gefunden");

        // Reset
        rst_n = 0;  clear = 0;  en = 0;  a = 0;  b = 0;
        @(negedge clk);
        rst_n = 1;  en = 1;

        // Zeile für Zeile: lesen, rechnen, vergleichen
        while ($fscanf(datei, "%d %d %d", a_wert, b_wert, soll) == 3) begin
            a = a_wert;  b = b_wert;              // Lücke 1
            @(negedge clk);
            zeilen++;
            assert (acc === soll) else       // Lücke 2
                $fatal(1, "Zeile %0d: acc = %0d, soll = %0d", zeilen, acc, soll);
        end

        $display("%0d Zeilen verglichen, alle gleich", zeilen);
        $finish;
    end

endmodule