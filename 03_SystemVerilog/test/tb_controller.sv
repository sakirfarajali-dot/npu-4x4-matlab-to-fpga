`timescale 1ns/1ps

module tb_controller;

    logic        clk = 0;
    logic        rst_n, start;
    logic [9:0]  K;
    logic        clear, lesen, holen, fertig;
    logic [8:0]  k;
    logic [3:0]  nummer;

    int werte [0:4] = '{1, 2, 7, 400, 512};            // mit diesen K testen wir
    logic [3:0] ist, soll;                              // clear, lesen, holen, fertig

    controller dut (
        .clk(clk), .rst_n(rst_n), .start(start), .K(K), .clear(clear),
        .lesen(lesen), .k(k), .holen(holen), .nummer(nummer), .fertig(fertig)
    );

    assign ist = {clear, lesen, holen, fertig};

    always #5 clk = ~clk;

    initial begin
        $dumpfile("wellen/controller.vcd");
        $dumpvars(0, tb_controller);

        // Reset
        rst_n = 0;  start = 0;  K = 1;
        @(negedge clk);
        assert (ist === 0) else $fatal(1, "Beim Reset ist nicht alles 0: %b", ist);
        rst_n = 1;

        for (int w = 0; w < 5; w++) begin
            K = werte[w];
            start = 1;
            @(negedge clk);

            // Takt t = 0 ist der erste Takt nach dem Start
            for (int t = 0; t < K + 20; t++) begin
                start = (t == 5);                       // start mittendrin darf nicht stören
                soll  = {t == 0, t < K, t >= K + 2 && t < K + 18, t == K + 19};
                assert (ist === soll) else
                    $fatal(1, "K = %0d, Takt %0d: %b statt %b (clear, lesen, holen, fertig)",
                           K, t, ist, soll);
                if (lesen) assert (k === t) else
                    $fatal(1, "K = %0d, Takt %0d: k ist %0d", K, t, k);
                if (holen) assert (nummer === t - K - 2) else
                    $fatal(1, "K = %0d, Takt %0d: nummer ist %0d", K, t, nummer);
                @(negedge clk);
            end

            assert (ist === 0) else $fatal(1, "K = %0d: danach ist nicht alles 0", K);
            $display("K = %4d: fertig nach %4d Takten", K, K + 20);
        end

        // Reset mitten in einem Block: alles muss sofort aus sein
        K = 7;  start = 1;
        @(negedge clk);
        start = 0;
        repeat (3) @(negedge clk);
        rst_n = 0;
        #1;
        assert (ist === 0) else $fatal(1, "Reset mittendrin wirkt nicht: %b", ist);

        $display("Alle Tests bestanden");
        $finish;
    end

endmodule
