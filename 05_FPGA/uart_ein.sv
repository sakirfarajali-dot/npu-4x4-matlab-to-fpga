// uart_ein.sv
// UART-Empfänger: macht aus den Bits auf einer Leitung wieder Bytes.
// Ruhe = 1, dann Startbit 0, 8 Datenbits (das kleinste zuerst), Stoppbit 1.

module uart_ein #(
    parameter TAKTE_PRO_BIT = 217               // 25 MHz / 115200 Bit pro Sekunde
) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       rx,                      // Leitung vom Mac
    output logic [7:0] zahl,
    output logic       gueltig                  // einen Takt lang 1: zahl ist neu
);

    logic [1:0]                       rx_reg;   // 2 Register, weil rx nicht zu unserem Takt passt
    logic                             aktiv;    // 1: ein Byte kommt gerade
    logic [$clog2(TAKTE_PRO_BIT)-1:0] zaehler;  // Takte bis zur Mitte vom nächsten Bit
    logic [3:0]                       bit_nr;   // 0 = Startbit, 1 bis 8 = Daten, 9 = Stoppbit

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_reg  <= 2'b11;
            aktiv   <= 0;
            zaehler <= 0;
            bit_nr  <= 0;
            zahl    <= 0;
            gueltig <= 0;
        end else begin
            rx_reg  <= {rx_reg[0], rx};
            gueltig <= 0;

            if (!aktiv) begin
                zaehler <= TAKTE_PRO_BIT / 2;           // halbes Bit warten: dann sind wir in der Mitte
                bit_nr  <= 0;
                if (!rx_reg[1]) aktiv <= 1;             // die Leitung fällt auf 0
            end else if (zaehler != 0) begin
                zaehler <= zaehler - 1;
            end else begin                              // Mitte von einem Bit
                zaehler <= TAKTE_PRO_BIT - 1;
                bit_nr  <= bit_nr + 1;
                if (bit_nr == 0) begin
                    if (rx_reg[1]) aktiv <= 0;          // war nur eine Störung
                end else if (bit_nr <= 8) begin
                    zahl <= {rx_reg[1], zahl[7:1]};
                end else begin
                    aktiv   <= 0;
                    gueltig <= rx_reg[1];               // ohne Stoppbit ist das Byte kaputt
                end
            end
        end
    end

endmodule
