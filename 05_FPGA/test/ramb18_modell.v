// ramb18_modell.v
// Einfaches Modell für einen RAM-Block vom Artix-7, nur für teste_netzliste.sh.
// Kann nur die Betriebsart, die yosys hier benutzt: SDP, 512 Plätze mit 36 Bit, READ_FIRST, ein Takt.
module RAMB18E1 #(parameter INIT_A=0, INIT_B=0, DOA_REG=0, DOB_REG=0, RAM_MODE="SDP", READ_WIDTH_A=36, READ_WIDTH_B=0,
  SRVAL_A=0, SRVAL_B=0, WRITE_MODE_A="READ_FIRST", WRITE_MODE_B="READ_FIRST", WRITE_WIDTH_A=0, WRITE_WIDTH_B=36)
 (input [13:0] ADDRARDADDR, ADDRBWRADDR, input CLKARDCLK, CLKBWRCLK, input [15:0] DIADI, DIBDI, input [1:0] DIPADIP, DIPBDIP,
  output reg [15:0] DOADO, DOBDO, output reg [1:0] DOPADOP, DOPBDOP, input ENARDEN, ENBWREN, REGCEAREGCE, REGCEB,
  RSTRAMARSTRAM, RSTRAMB, RSTREGARSTREG, RSTREGB, input [1:0] WEA, input [3:0] WEBWE);
  reg [35:0] m [0:511];
  wire [35:0] di = {DIPBDIP, DIPADIP, DIBDI, DIADI};
  integer i;
  always @(posedge CLKARDCLK) begin
    if (ENARDEN) {DOPBDOP, DOPADOP, DOBDO, DOADO} <= m[ADDRARDADDR[13:5]];
    if (ENBWREN) for (i=0;i<4;i=i+1) if (WEBWE[i]) begin
      m[ADDRBWRADDR[13:5]][8*i +: 8] <= di[8*i +: 8];
      m[ADDRBWRADDR[13:5]][32+i] <= di[32+i];
    end
  end
endmodule
