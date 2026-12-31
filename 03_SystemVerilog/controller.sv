// controller.sv
// Zustandsautomat: führt einen Block durch die NPU.

module controller (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        start,          // 1: neuen Block rechnen
    input  logic [9:0]  K,              // Anzahl der Zahlenpaare, 1 bis 512
    output logic        clear,          // alte Summen löschen
    output logic        lesen,          // Platz k aus Input und Weight Buffer lesen
    output logic [8:0]  k,
    output logic        holen,          // Summe nummer abholen
    output logic [3:0]  nummer,
    output logic        fertig,         // einen Takt lang 1, wenn alles gespeichert ist
    output logic        fehler          // 1: letzter Start abgelehnt, weil K nicht passt
);

    typedef enum logic [2:0] {WARTEN, LESEN, PAUSE, HOLEN, ENDE} zustand_t;

    zustand_t   zustand, naechster;
    logic [8:0] zaehler;                // zählt die Takte im jetzigen Zustand
    logic       K_ok;                   // 1: K liegt zwischen 1 und 512

    assign K_ok = (K >= 1) && (K <= 512);

    // 1. Wohin als Nächstes?
    always_comb begin
        naechster = zustand;                                // normalerweise bleiben
        case (zustand)
            WARTEN:  if (start && K_ok)    naechster = LESEN;
            LESEN:   if (zaehler == K - 1) naechster = PAUSE;   // K Takte
            PAUSE:   if (zaehler == 1)     naechster = HOLEN;   // 2 Takte
            HOLEN:   if (zaehler == 15)    naechster = ENDE;    // 16 Takte
            ENDE:    if (zaehler == 1)     naechster = WARTEN;  // 2 Takte
            default:                       naechster = WARTEN;
        endcase
    end

    // 2. Zustand, Zähler und Fehler merken
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            zustand <= WARTEN;
            zaehler <= 0;
            fehler  <= 0;
        end else begin
            zustand <= naechster;
            zaehler <= (naechster == zustand) ? zaehler + 1 : 0;
            if (zustand == WARTEN && start)
                fehler <= !K_ok;
        end
    end

    // 3. Was ist in welchem Zustand an?
    assign lesen  = (zustand == LESEN);
    assign k      = zaehler;
    assign clear  = lesen && (zaehler == 0);
    assign holen  = (zustand == HOLEN);
    assign nummer = zaehler[3:0];
    assign fertig = (zustand == ENDE) && (zaehler == 1);

endmodule
