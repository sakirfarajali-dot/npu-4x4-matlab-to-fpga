`timescale 1ns/1ps
// tb_uart.sv
// Schickt alle 256 Bytes durch Sender und Empfänger. Danach mit einem Mac, der 2 % zu schnell
// oder zu langsam ist, und mit zwei Fehlern auf der Leitung.

module tb_uart;

    logic       clk = 0, rst_n = 0, senden = 0, frei, tx, gueltig;
    logic       von_hand = 1, leitung = 1;      // von_hand 1: die Testbench ist der Sender
    logic [7:0] zahl, empfangen;
    int         anzahl = 0;
    logic [7:0] letztes;

    uart_aus u_aus (.clk(clk), .rst_n(rst_n), .zahl(zahl), .senden(senden), .frei(frei), .tx(tx));
    uart_ein u_ein (.clk(clk), .rst_n(rst_n), .rx(von_hand ? leitung : tx), .zahl(empfangen), .gueltig(gueltig));

    always #20 clk = ~clk;                      // 25 MHz
    always @(posedge clk) if (gueltig) begin anzahl++; letztes <= empfangen; end

    task schicke(input logic [7:0] b, input real bitzeit, input logic stopp);
        leitung = 0; #(bitzeit);
        for (int i = 0; i < 8; i++) begin leitung = b[i]; #(bitzeit); end
        leitung = stopp; #(bitzeit);
        leitung = 1;
    endtask

    real zeit;
    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1;

        von_hand = 0;
        for (int i = 0; i < 256; i++) begin
            while (!frei) @(negedge clk);
            zahl = i; senden = 1; @(negedge clk); senden = 0;
            while (!frei) @(negedge clk);
            assert (anzahl == i + 1 && letztes === i[7:0]) else $fatal(1, "Byte %0d: %0d", i, letztes);
        end

        von_hand = 1;
        for (int j = 0; j < 3; j++) begin
            zeit = 1.0e9 / 115200 * (0.98 + 0.02 * j);
            anzahl = 0;
            for (int i = 0; i < 256; i++) begin         // ohne Pause hintereinander
                schicke(i, zeit, 1);
                assert (letztes === i[7:0]) else $fatal(1, "Bitzeit %0.0f, Byte %0d: %0d", zeit, i, letztes);
            end
            assert (anzahl == 256) else $fatal(1, "%0d statt 256 Bytes", anzahl);
        end

        anzahl = 0;
        leitung = 0; #1000; leitung = 1; #100000;       // kurze Störung
        schicke(8'h55, 8680, 0); #200000;               // Stoppbit fehlt
        assert (anzahl == 0) else $fatal(1, "Stoerung wurde als Byte gelesen");
        schicke(8'hA7, 8680, 1); #10000;
        assert (anzahl == 1 && letztes === 8'hA7) else $fatal(1, "nach der Stoerung falsch");

        $display("UART: 1024 Bytes richtig, auch 2 %% zu schnell und zu langsam, Stoerungen erkannt");
        $finish;
    end
endmodule
