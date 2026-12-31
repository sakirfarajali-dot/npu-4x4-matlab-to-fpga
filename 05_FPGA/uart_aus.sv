// uart_aus.sv
// UART-Sender: schickt ein Byte Bit für Bit über eine Leitung.

module uart_aus #(
    parameter TAKTE_PRO_BIT = 217               // 25 MHz / 115200 Bit pro Sekunde
) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [7:0] zahl,
    input  logic       senden,                  // 1: zahl abschicken, wirkt nur bei frei = 1
    output logic       frei,                    // 1: bereit für das nächste Byte
    output logic       tx                       // Leitung zum Mac
);

    logic [9:0]                       bits;     // Stoppbit, 8 Datenbits, Startbit
    logic [3:0]                       rest;     // so viele Bits fehlen noch
    logic [$clog2(TAKTE_PRO_BIT)-1:0] zaehler;

    assign frei = (rest == 0);
    assign tx   = bits[0];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bits    <= '1;                              // Ruhe = 1
            rest    <= 0;
            zaehler <= 0;
        end else if (frei) begin
            zaehler <= TAKTE_PRO_BIT - 1;
            if (senden) begin
                bits <= {1'b1, zahl, 1'b0};
                rest <= 10;
            end
        end else if (zaehler != 0) begin
            zaehler <= zaehler - 1;
        end else begin
            zaehler <= TAKTE_PRO_BIT - 1;
            bits    <= {1'b1, bits[9:1]};               // nächstes Bit
            rest    <= rest - 1;
        end
    end

endmodule
