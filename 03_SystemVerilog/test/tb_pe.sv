`timescale 1ns/1ps

module tb_pe;

    logic               clk = 0;
    logic               rst_n, clear, en;
    logic signed [7:0]  a_in, b_in, a_out, b_out;
    logic signed [31:0] acc;

    pe dut (
        .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
        .a_in(a_in), .b_in(b_in), .a_out(a_out), .b_out(b_out), .acc(acc)
    );

    always #5 clk = ~clk;

    // Prüft alle drei Ausgänge auf einmal
    task pruefe(input string name, input int a_soll, input int b_soll, input int acc_soll);
        assert (a_out === a_soll && b_out === b_soll && acc === acc_soll) else
            $fatal(1, "%s: a_out = %0d, b_out = %0d, acc = %0d", name, a_out, b_out, acc);
    endtask

    initial begin
        $dumpfile("wellen/pe.vcd");
        $dumpvars(0, tb_pe);

        // Reset
        rst_n = 0;  clear = 0;  en = 0;  a_in = 0;  b_in = 0;
        @(negedge clk);
        rst_n = 1;

        // 2 * 3
        en = 1;  a_in = 2;  b_in = 3;
        @(negedge clk);
        pruefe("2*3", 2, 3, 6);

        // -4 * 5
        a_in = -4;  b_in = 5;
        @(negedge clk);
        pruefe("-4*5", -4, 5, -14);          // 6 + (-20)

        // Pause: neue Eingaben dürfen nichts ändern
        en = 0;  a_in = 9;  b_in = 9;
        @(negedge clk);
        pruefe("Pause", -4, 5, -14);

        // Löschen
        clear = 1;
        @(negedge clk);
        pruefe("Loeschen", 0, 0, 0);

        $display("Alle Tests bestanden");
        $finish;
    end

endmodule
