// pads.svh
// Signal-Pads aus dem PDK, kurz aufgeschrieben.
// PAD_EIN  = Signal kommt von aussen in den Chip.
// PAD_AUS  = Signal geht vom Chip nach aussen.
// Die Leitungen frei_... sind unbenutzt. Sie haben nur einen Namen, damit LVS die Anschluesse findet.
// Die Leitungen esd_hoch / esd_tief sind 3,3-V-Signale: Jedes Pad gibt sie selbst aus.

`ifdef USE_POWER_PINS
  // Ringleitungen: laufen durch alle Pads einmal rund um den Chip
  `define PAD_STROM \
    .VDDIO(vddio), .VDDIO_Q(vddio_q), .VDDA(vdda), .VSWITCH(vddio), \
    .VCCD(vccd),   .VCCHIB(vccd), \
    .VSSIO(vssio), .VSSIO_Q(vssio_q), .VSSA(vssa), .VSSD(vssd),
`else
  `define PAD_STROM
`endif

`define PAD_GPIO(NAME, AUSSEN, HINAUS, HEREIN, OE_AUS, EIN_AUS, MODUS) \
  wire esd_hoch, esd_tief; \
  (* keep *) wire frei_in_h, frei_noesd, frei_esd0, frei_esd1; \
  (* keep *) sky130_ef_io__gpiov2_pad NAME ( \
    `PAD_STROM \
    .PAD(AUSSEN), .OUT(HINAUS), .IN(HEREIN), \
    .OE_N(OE_AUS), .INP_DIS(EIN_AUS), .DM(MODUS), \
    .TIE_HI_ESD(esd_hoch), .TIE_LO_ESD(esd_tief), \
    .HLD_H_N(esd_hoch), .ENABLE_H(esd_hoch), .ENABLE_VDDA_H(esd_hoch), \
    .ENABLE_INP_H(esd_tief), .ENABLE_VSWITCH_H(esd_tief), \
    .ENABLE_VDDIO(1'b1), .IB_MODE_SEL(1'b0), .VTRIP_SEL(1'b0), \
    .SLOW(1'b0), .HLD_OVR(1'b0), \
    .ANALOG_EN(1'b0), .ANALOG_SEL(1'b0), .ANALOG_POL(1'b0), \
    .IN_H(frei_in_h), .PAD_A_NOESD_H(frei_noesd), .PAD_A_ESD_0_H(frei_esd0), .PAD_A_ESD_1_H(frei_esd1), \
    .AMUXBUS_A(), .AMUXBUS_B() \
  );

`define PAD_EIN(NAME, AUSSEN, INNEN) \
  `PAD_GPIO(NAME, AUSSEN, 1'b0, INNEN, 1'b1, 1'b0, 3'b001)

`define PAD_AUS(NAME, AUSSEN, INNEN) \
  `PAD_GPIO(NAME, AUSSEN, INNEN, , 1'b0, 1'b1, 3'b110)
