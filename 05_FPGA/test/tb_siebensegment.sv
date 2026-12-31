// tb_siebensegment.sv
// Zeigt alle Ziffern im Terminal, so wie sie auf dem Board aussehen sollen

module tb_siebensegment;

    logic [3:0] ziffer;
    logic [6:0] seg;

    siebensegment dut (.ziffer(ziffer), .seg(seg));

    // Das Zeichen, wenn der Strich leuchtet, sonst ein Leerzeichen
    function [7:0] bild(input int strich, input [7:0] zeichen);
        return seg[strich] ? " " : zeichen;
    endfunction

    initial begin
        for (int zeile = 0; zeile < 3; zeile++) begin
            for (int z = 0; z < 10; z++) begin
                ziffer = z;
                #1;
                case (zeile)
                    0: $write(" %s  ",   bild(0, "_"));
                    1: $write("%s%s%s ", bild(5, "|"), bild(6, "_"), bild(1, "|"));
                    2: $write("%s%s%s ", bild(4, "|"), bild(3, "_"), bild(2, "|"));
                endcase
            end
            $write("\n");
        end
    end

endmodule
