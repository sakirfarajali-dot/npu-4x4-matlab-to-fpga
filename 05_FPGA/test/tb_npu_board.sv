`timescale 1ns/1ps
// tb_npu_board.sv
// Das ganze Board, nur über seine Pins. Die Testbench spielt den Mac: sie schickt das Netz und
// alle Bilder über die UART-Leitung und vergleicht jede Antwort mit MATLAB.
// +falsch: ein einziges Gewicht wird verändert. Dann MUSS der Test einen Fehler melden.

module tb_npu_board;

`ifdef NETZLISTE
    localparam int BIT = 217, PAUSE = 23;               // Werte vom echten Board
`else
    localparam int BIT = 8,   PAUSE = 12;               // schneller, sonst dauert es zu lange
`endif

    logic        clk = 0, btnC = 0, rx = 1, tx;
    logic [15:0] led;
    logic [6:0]  seg;
    logic [3:0]  an;

`ifdef NETZLISTE
    npu_board dut (.*);                                 // Parameter sind schon eingebaut
`else
    npu_board #(.TAKTE_PRO_BIT(BIT), .PAUSE_BITS(PAUSE)) dut (.*);
`endif

    always #5 clk = ~clk;                               // 100 MHz

    // Mac: ein Byte senden. 1 Bit = BIT Takte zu 40 ns
    int summe = 0;
    task schicke(input logic [7:0] b);
        rx = 0; #(BIT * 40);
        for (int i = 0; i < 8; i++) begin rx = b[i]; #(BIT * 40); end
        rx = 1; #(BIT * 40);
        summe += b;
    endtask

    // Mac: läuft immer mit und merkt sich jedes empfangene Byte
    logic [7:0] antwort [0:63];
    int         empfangen = 0;
    logic [7:0] e;
    initial forever begin
        @(negedge tx);
        #(BIT * 60);
        for (int i = 0; i < 8; i++) begin e[i] = tx; #(BIT * 40); end
        antwort[empfangen] = e;
        empfangen++;
    end

    task warte_auf(input int anzahl);
        for (int i = 0; i < 100000 && empfangen < anzahl; i++) #100;
        #(BIT * 100);
        assert (empfangen == anzahl) else $fatal(1, "%0d statt %0d Bytes Antwort", empfangen, anzahl);
        empfangen = 0;
    endtask

    // Liest eine Stelle der Anzeige und gibt die Ziffer zurück
    function int ziffer_von(input logic [6:0] s);
        case (s)
            7'b1000000: return 0;  7'b1111001: return 1;  7'b0100100: return 2;  7'b0110000: return 3;
            7'b0011001: return 4;  7'b0010010: return 5;  7'b0000010: return 6;  7'b1111000: return 7;
            7'b0000000: return 8;  7'b0010000: return 9;  default:    return -1;
        endcase
    endfunction

    int netz, bilder, n, soll, K, bloecke, r, f, s, fehlerhaft;
    int bild [0:1599], y [0:39], t [0:3], z [0:3];
    int anzahl = 0, richtig = 0, gruppen = 100, ab = 0, gesehen;

    task schicke_netz;
        int kopf [0:5];
        int w [0:13183];
        int p;
        p = 0;
        netz = $fopen("../03_SystemVerilog/testdaten/gewichte.txt", "r");
        if (netz == 0) $fatal(1, "gewichte.txt nicht gefunden");
        for (int i = 0; i < 2; i++) begin
            n = $fscanf(netz, "%d %d %d %d %d", K, bloecke, r, f, s);
            kopf[3*i] = f & 255;  kopf[3*i+1] = f >> 8;  kopf[3*i+2] = s;
            for (int j = 0; j < 4 * K * bloecke; j++) begin n = $fscanf(netz, "%d", w[p]); p++; end
        end
        $fclose(netz);
        assert (p == 13184) else $fatal(1, "%0d Gewichte", p);
        if ($test$plusargs("falsch")) w[9000] = w[9000] ^ 64;
        schicke("W");
        summe = 0;
        for (int i = 0; i < 6; i++) schicke(kopf[i]);
        for (int i = 0; i < p; i++) schicke(w[i]);
        warte_auf(1);
        assert (antwort[0] === summe[7:0]) else $fatal(1, "Pruefsumme %0d statt %0d", antwort[0], summe[7:0]);
        assert (led[0] && !led[3]) else $fatal(1, "LEDs nach dem Netz falsch");
    endtask

    initial begin
        n = $value$plusargs("gruppen=%d", gruppen);
        n = $value$plusargs("ab=%d", ab);               // so viele Gruppen überspringen
        btnC = 1; #500; btnC = 0; #500;

        schicke("?");  warte_auf(1);
        assert (antwort[0] == "N") else $fatal(1, "ohne Netz muss N kommen");
        schicke_netz;
        schicke("?");  warte_auf(1);
        assert (antwort[0] == "J") else $fatal(1, "mit Netz muss J kommen");

        // Kabel mitten im Bild gezogen: das Board muss von selbst wieder bereit sein
        schicke("B");
        for (int i = 0; i < 700; i++) schicke(i);
        assert (led[1]) else $fatal(1, "LED Empfang ist aus");
        #((2.0 ** PAUSE) * 40 + 2000);
        assert (!led[1] && led[3] && empfangen == 0) else $fatal(1, "Abbruch nicht erkannt");
        $display("Netz geladen, Abbruch mitten im Bild erkannt");

        bilder = $fopen("../03_SystemVerilog/testdaten/bilder.txt", "r");
        for (int i = 0; i < 1644 * ab; i++) n = $fscanf(bilder, "%d", soll);
        while (anzahl < 4 * gruppen && $fscanf(bilder, "%d", bild[0]) == 1) begin
            for (int i = 1; i < 1600; i++) n = $fscanf(bilder, "%d", bild[i]);
            for (int i = 0; i < 40; i++)   n = $fscanf(bilder, "%d", y[i]);
            for (int i = 0; i < 4; i++)    n = $fscanf(bilder, "%d", t[i]);

            schicke("B");
            for (int i = 0; i < 1600; i++) schicke(bild[i]);
            warte_auf(46);

            for (int i = 0; i < 40; i++)
                assert ($signed(antwort[i]) === y[i][7:0]) else
                    $fatal(1, "Bild %0d, Ausgang %0d: %0d statt %0d", anzahl + i % 4 + 1, i / 4, $signed(antwort[i]), y[i]);

            // Die Ziffern in der Antwort: größter Ausgang, hier noch einmal selbst gesucht
            for (int b = 0; b < 4; b++) begin
                z[b] = 0;
                for (int i = 1; i < 10; i++) if (y[4*i+b] > y[4*z[b]+b]) z[b] = i;
                assert (antwort[40+b] === z[b][7:0]) else $fatal(1, "Bild %0d: Ziffer %0d statt %0d", anzahl+b+1, antwort[40+b], z[b]);
                if (z[b] == t[b]) richtig++;
            end
            assert (led[2] && !led[3]) else $fatal(1, "LEDs nach den Bildern falsch");

            // Einmal auch die Anzeige ablesen: alle 4 Stellen nacheinander
            if (anzahl == 0) begin
                gesehen = 0;
                for (int i = 0; i < 4 * 32768 / 1000 + 2; i++) begin
                    for (int b = 0; b < 4; b++)
                        if (an === ~(4'b1000 >> b)) begin
                            assert (ziffer_von(seg) == z[b]) else $fatal(1, "Anzeige Stelle %0d falsch", b);
                            gesehen = gesehen | (1 << b);
                        end
                    #40000;
                end
                assert (gesehen == 15) else $fatal(1, "nicht alle Stellen leuchten: %b", gesehen);
                $display("Anzeige zeigt %0d %0d %0d %0d", z[0], z[1], z[2], z[3]);
            end
            anzahl += 4;
        end
        $display("%0d Bilder ueber UART: alle %0d Ausgaenge wie in MATLAB, %0d Ziffern richtig", anzahl, anzahl * 10, richtig);
        $display("%0d Takte fuer 4 Bilder", antwort[44] + 256 * antwort[45]);
        $finish;
    end
endmodule
