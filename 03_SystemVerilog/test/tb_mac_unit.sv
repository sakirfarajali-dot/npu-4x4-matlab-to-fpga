`timescale 1ns/1ps

module tb_mac_unit;

    logic               clk = 0;
    logic               rst_n, clear, en;
    logic signed [7:0]  a, b;
    logic signed [31:0] acc;

    // Deine MAC-Einheit anschließen
    mac_unit dut (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .a(a), .b(b), .acc(acc)
    );

    // Takt: alle 5 ns umschalten
    always #5 clk = ~clk;

    initial begin
        // VCD-Datei anlegen und alle Signale aufzeichnen
        $dumpfile("wellen/mac_unit.vcd");
        $dumpvars(0, tb_mac_unit);

        // Reset
        rst_n = 0;  clear = 0;  en = 0;  a = 0;  b = 0;
        @(negedge clk);
        rst_n = 1;

        // Schritt 1: 1 * 1
        en = 1;  a = 1;  b = 1;
        @(negedge clk);
        assert (acc === 1) else $fatal(1, "1*1: acc = %0d", acc);

        // Schritt 2: 2 * 3
        a = 2;  b = 3;
        @(negedge clk);
        assert (acc === 7) else $fatal(1, "2*3: acc = %0d", acc);     // 1 + 2*3

        // Pause: nicht rechnen
        en = 0;
        @(negedge clk);
        assert (acc === 7) else $fatal(1, "Pause: acc = %0d", acc);   // bleibt gleich

        // Summe löschen
        clear = 1;
        @(negedge clk);
        assert (acc === 0) else $fatal(1, "clear: acc = %0d", acc);   // gelöscht

        // Schritt 3: negative Zahl, -3 * 2
        clear = 0;  en = 1;  a = -3;  b = 2;
        @(negedge clk);
        assert (acc === -6) else $fatal(1, "-3*2: acc = %0d", acc);   // 0 + (-3)*2

        $display("Alle Tests bestanden");
        $finish;
    end

endmodule