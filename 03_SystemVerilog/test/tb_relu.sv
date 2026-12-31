`timescale 1ns/1ps

module tb_relu;

    logic signed [31:0] ein, aus;

    relu dut (.ein(ein), .aus(aus));

    task pruefe(input int x, input int soll);
        ein = x;
        #1;                                      // kurz warten, hier gibt es keinen Takt
        assert (aus === soll) else
            $fatal(1, "relu(%0d) = %0d, richtig ist %0d", x, aus, soll);
    endtask

    initial begin
        pruefe(5, 5);
        pruefe(0, 0);
        pruefe(-1, 0);
        pruefe(114688, 114688);
        pruefe(-6104, 0);
        pruefe(32'sh7FFFFFFF, 32'sh7FFFFFFF);    // größte Zahl
        pruefe(32'sh80000000, 0);                // kleinste Zahl
        $display("Alle Tests bestanden");
        $finish;
    end

endmodule
