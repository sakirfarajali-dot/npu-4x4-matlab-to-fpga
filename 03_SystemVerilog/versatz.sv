// versatz.sv
// Baut die Treppe: Zahl n kommt n Takte später heraus.

module versatz (
    input  logic            clk,
    input  logic            rst_n,
    input  logic            clear,
    input  logic            en,
    input  logic [3:0][7:0] ein,
    output logic [3:0][7:0] aus
);

    logic      [7:0] r1;        // 1 Register
    logic [1:0][7:0] r2;        // 2 Register hintereinander
    logic [2:0][7:0] r3;        // 3 Register hintereinander

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r1 <= 0;  r2 <= 0;  r3 <= 0;
        end else if (clear) begin
            r1 <= 0;  r2 <= 0;  r3 <= 0;
        end else if (en) begin
            r1 <= ein[1];
            r2 <= {r2[0], ein[2]};          // alle eins weiter, neue Zahl hinein
            r3 <= {r3[1:0], ein[3]};
        end
    end

    assign aus[0] = ein[0];     // sofort
    assign aus[1] = r1;         // 1 Takt später
    assign aus[2] = r2[1];      // 2 Takte später
    assign aus[3] = r3[2];      // 3 Takte später

endmodule
