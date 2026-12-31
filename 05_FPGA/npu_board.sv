// npu_board.sv
// Die ganze NPU auf dem Basys 3, verbunden mit dem Mac über das USB-Kabel.
// Die 4 Stellen der Anzeige zeigen die 4 erkannten Ziffern, Bild 1 steht links.

module npu_board #(
    parameter TAKTE_PRO_BIT = 217,              // 25 MHz / 115200 Bit pro Sekunde
    parameter PAUSE_BITS    = 23
) (
    input  logic        clk,                    // 100 MHz vom Board
    input  logic        btnC,                   // mittlerer Knopf: Neustart
    input  logic        rx,                     // Bytes vom Mac
    output logic        tx,                     // Bytes zum Mac
    output logic [15:0] led,
    output logic [6:0]  seg,
    output logic [3:0]  an
);

    // Takt durch 4 teilen: 25 MHz. Der Quantizer schafft keine 100 MHz.
    logic [1:0] teiler = 0;
    logic       clk25;

    always_ff @(posedge clk) teiler <= teiler + 1;
    assign clk25 = teiler[1];

    // Reset: beim Einschalten und solange der Knopf gedrückt ist
    logic [3:0] rst_reg = 0;
    logic       rst_n;

    always_ff @(posedge clk25 or posedge btnC) begin
        if (btnC) rst_reg <= 0;
        else      rst_reg <= {rst_reg[2:0], 1'b1};
    end
    assign rst_n = rst_reg[3];

    // Die drei Teile
    logic [7:0]      rx_zahl, tx_zahl;
    logic            rx_gueltig, tx_senden, tx_frei;
    logic [3:0][3:0] ziffer;
    logic            ziffer_da, netz_da, empfang, fehler;

    uart_ein #(.TAKTE_PRO_BIT(TAKTE_PRO_BIT)) u_ein (
        .clk(clk25), .rst_n(rst_n), .rx(rx), .zahl(rx_zahl), .gueltig(rx_gueltig)
    );

    uart_aus #(.TAKTE_PRO_BIT(TAKTE_PRO_BIT)) u_aus (
        .clk(clk25), .rst_n(rst_n), .zahl(tx_zahl), .senden(tx_senden), .frei(tx_frei), .tx(tx)
    );

    steuerung #(.PAUSE_BITS(PAUSE_BITS)) u_steuerung (
        .clk(clk25), .rst_n(rst_n),
        .rx_zahl(rx_zahl), .rx_gueltig(rx_gueltig),
        .tx_zahl(tx_zahl), .tx_senden(tx_senden), .tx_frei(tx_frei),
        .ziffer(ziffer), .ziffer_da(ziffer_da), .netz_da(netz_da), .empfang(empfang), .fehler(fehler)
    );

    // Anzeige: immer nur eine Stelle leuchtet, aber der Wechsel ist zu schnell für das Auge
    logic [24:0] zaehler = 0;
    logic [1:0]  stelle;                        // 0 = Bild 1

    always_ff @(posedge clk25) zaehler <= zaehler + 1;
    assign stelle = zaehler[16:15];

    siebensegment u_anzeige (.ziffer(ziffer[stelle]), .seg(seg));

    assign an = ziffer_da ? ~(4'b1000 >> stelle) : 4'b1111;

    // LEDs: 0 Netz geladen, 1 Empfang, 2 Ergebnis da, 3 Fehler, 15 blinkt: das Board lebt
    assign led = {zaehler[24], 11'b0, fehler, ziffer_da, empfang, netz_da};

endmodule
