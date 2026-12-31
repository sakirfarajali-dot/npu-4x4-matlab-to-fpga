// steuerung.sv
// Der Chef der NPU: nimmt Bytes vom Mac an, rechnet beide Schichten und schickt die Antwort.
//
// Mac schickt                                        Board antwortet
// '?'                                                1 Byte: 'N' = kein Netz da, 'J' = Netz da
// 'W', 6 Bytes Einstellungen, 13184 Gewichte         1 Byte: Summe aller 13190 Bytes (nur 8 Bit)
// 'B', 1600 Bildpunkte (4 Bilder)                    46 Bytes: 40 Ausgänge, 4 Ziffern, 2 Bytes Takte

module steuerung #(
    parameter PAUSE_BITS = 23                   // nach 2^23 Takten ohne Byte wird abgebrochen (0,34 s)
) (
    input  logic            clk,
    input  logic            rst_n,

    // UART
    input  logic [7:0]      rx_zahl,
    input  logic            rx_gueltig,
    output logic [7:0]      tx_zahl,
    output logic            tx_senden,
    input  logic            tx_frei,

    // Anzeige
    output logic [3:0][3:0] ziffer,             // erkannte Ziffer von jedem Bild
    output logic            ziffer_da,          // 1: die Ziffern sind echt
    output logic            netz_da,            // 1: Gewichte sind geladen
    output logic            empfang,            // 1: ein Netz oder Bilder kommen gerade
    output logic            fehler              // 1: Übertragung abgebrochen oder NPU lehnt K ab
);

    // Das Netz: 400 -> 32 -> 10. Schicht 2 rechnet 12 Spalten, die letzten 2 sind Nullen.
    localparam int BILDPUNKTE   = 400;
    localparam int NEURONEN     = 32;
    localparam int GEWICHTE     = 400 * 8 + 32 * 3;     // Plätze mit je 4 Gewichten
    localparam int NETZ_BYTES   = 6 + 4 * GEWICHTE;
    localparam int BILDER_BYTES = 4 * BILDPUNKTE;

    typedef enum logic [3:0] {
        WARTEN, NETZ, BILDER,                           // Bytes vom Mac
        LADE_A, LADE_B, STARTEN, RECHNEN, REST,         // eine Schicht rechnen
        ANTWORT, SENDE_LESE, SENDE                      // Bytes zum Mac
    } zustand_t;

    zustand_t   zustand;
    logic       schicht;                        // 0 = Schicht 1, 1 = Schicht 2
    logic [2:0] block;
    logic [9:0] K;
    logic [2:0] letzter_block;
    logic       rechnet;                        // 1: die NPU hat zu tun

    assign K             = schicht ? NEURONEN : BILDPUNKTE;
    assign letzter_block = schicht ? 2 : 7;
    assign rechnet       = (zustand == LADE_A)  || (zustand == LADE_B) || (zustand == STARTEN) ||
                           (zustand == RECHNEN) || (zustand == REST);

    // ---------------------------------------------------------------- Empfang
    logic [13:0]             byte_nr;           // so viele Bytes sind schon da
    logic [31:0]             wort;              // die letzten 4 Bytes
    logic [7:0]              summe;             // Prüfsumme
    logic [PAUSE_BITS-1:0]   pause;             // Takte seit dem letzten Byte
    logic [1:0][15:0]        faktor;            // Einstellungen von beiden Schichten
    logic [1:0][4:0]         schieben;
    logic [31:0]             wort_neu;
    logic                    wort_voll;         // 1: mit diesem Byte sind 4 zusammen
    logic [13:0]             gewicht_byte;      // Nummer ohne die 6 Einstellungen

    assign wort_neu     = {rx_zahl, wort[31:8]};
    assign gewicht_byte = byte_nr - 6;
    assign wort_voll    = rx_gueltig && ((zustand == NETZ)   ? (byte_nr >= 6 && gewicht_byte[1:0] == 3) :
                                         (zustand == BILDER) && (byte_nr[1:0] == 3));
    assign empfang      = (zustand == NETZ) || (zustand == BILDER);

    // -------------------------------------------------------- Gewichtsspeicher
    logic [11:0] zeiger;                        // nächstes Gewicht, läuft durch beide Schichten
    logic [31:0] gewicht;

    speicher #(.PLAETZE(GEWICHTE), .BITS(32)) u_gewichte (
        .clk(clk), .schreiben(zustand == NETZ && wort_voll), .schreib_platz(gewicht_byte[13:2]),
        .ein(wort_neu), .lese_platz(zeiger), .aus(gewicht)
    );

    // ------------------------------------------------------------------- Lader
    // Holt K Plätze und schreibt sie einen Takt später in den Input oder Weight Buffer.
    logic       laden_b;                        // 1: Gewichte holen
    logic       laden_a;                        // 1: Ergebnisse von Schicht 1 holen
    logic [9:0] lade_nr;
    logic       b_spaeter, a_spaeter;           // dasselbe, einen Takt später
    logic [8:0] nr_spaeter;

    assign laden_a = (zustand == LADE_A);
    assign laden_b = (zustand == LADE_B) ||
                     (zustand == RECHNEN && block != letzter_block && lade_nr < K);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_spaeter <= 0;
            b_spaeter <= 0;
        end else begin
            a_spaeter <= laden_a;
            b_spaeter <= laden_b;
        end
    end
    always_ff @(posedge clk)
        nr_spaeter <= lade_nr[8:0];

    // --------------------------------------------------------------------- NPU
    logic              npu_fertig, npu_fehler;
    logic              schreiben_a;
    logic [8:0]        schreib_platz;
    logic [31:0]       zahlen;
    logic signed [7:0] ergebnis;
    logic [4:0]        lese_nr;                 // 0 bis 15: Ergebnis holen, 16: fertig

    logic [31:0]       merker_aus;              // 4 Bilder, ein Neuron

    assign schreiben_a   = a_spaeter || (zustand == BILDER && wort_voll);
    assign schreib_platz = (zustand == BILDER) ? byte_nr[10:2] : nr_spaeter;
    assign zahlen        = (zustand == BILDER) ? wort_neu :
                           a_spaeter           ? merker_aus : gewicht;

    npu u_npu (
        .clk(clk), .rst_n(rst_n),
        .schreiben_a(schreiben_a), .schreiben_b(b_spaeter),
        .schreib_platz(schreib_platz), .zahlen(zahlen),
        .K(K), .relu_an(!schicht), .faktor(faktor[schicht]), .schieben(schieben[schicht]),
        .start(zustand == STARTEN), .fertig(npu_fertig), .fehler(npu_fehler),
        .lese_platz(lese_nr[3:0]), .ergebnis(ergebnis)
    );

    // ------------------------------------------------------------- Ergebnisse
    // Während Block b rechnet, werden die Ergebnisse von Block b-1 geholt.
    // Platz i der NPU: Zeile i/4 = Bild, Spalte i%4 = Neuron. Jedes Bild hat einen eigenen Speicher.
    logic       holen, holen_spaeter;
    logic [2:0] fertiger_block;
    logic [4:0] neuron_spaeter;
    logic [1:0] bild_spaeter;
    logic [4:0] merker_platz;
    logic [5:0] sende_nr;                       // 0 bis 45: Byte der Antwort

    assign fertiger_block = (zustand == REST) ? block : block - 1;
    assign holen          = (lese_nr < 16) && (zustand == REST || (zustand == RECHNEN && block != 0));
    assign merker_platz   = laden_a ? lade_nr[4:0] : {1'b0, sende_nr[5:2]};

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) holen_spaeter <= 0;
        else        holen_spaeter <= holen;
    end
    always_ff @(posedge clk) begin
        neuron_spaeter <= {fertiger_block, lese_nr[1:0]};
        bild_spaeter   <= lese_nr[3:2];
    end

    genvar b;
    generate
        for (b = 0; b < 4; b++) begin : merker
            logic [7:0] zahl;
            speicher #(.PLAETZE(32), .BITS(8)) u_merker (
                .clk(clk), .schreiben(holen_spaeter && bild_spaeter == b), .schreib_platz(neuron_spaeter),
                .ein(ergebnis), .lese_platz(merker_platz), .aus(zahl)
            );
            assign merker_aus[8*b +: 8] = zahl;
        end
    endgenerate

    // ------------------------------------------------------------------ Senden
    logic [7:0]             kurz;               // Antwort, die nur 1 Byte hat
    logic [15:0]            takte;              // so lange hat die NPU gebraucht
    logic signed [7:0]      ausgang;            // Ausgang, der gerade gesendet wird
    logic [3:0][7:0]        groesste;           // größter Ausgang bis jetzt, für jedes Bild

    assign ausgang   = merker_aus[8*sende_nr[1:0] +: 8];
    assign tx_senden = tx_frei && (zustand == ANTWORT || zustand == SENDE);
    assign tx_zahl   = (zustand == ANTWORT) ? kurz :
                       (sende_nr < 40)      ? ausgang :
                       (sende_nr < 44)      ? {4'b0, ziffer[sende_nr[1:0]]} :
                       (sende_nr == 44)     ? takte[7:0] : takte[15:8];

    // --------------------------------------------------------- Zustandsautomat
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            zustand   <= WARTEN;
            schicht   <= 0;
            block     <= 0;
            byte_nr   <= 0;
            wort      <= 0;
            summe     <= 0;
            pause     <= 0;
            faktor    <= 0;
            schieben  <= 0;
            zeiger    <= 0;
            lade_nr   <= 0;
            lese_nr   <= 0;
            sende_nr  <= 0;
            kurz      <= 0;
            takte     <= 0;
            groesste  <= 0;
            ziffer    <= 0;
            ziffer_da <= 0;
            netz_da   <= 0;
            fehler    <= 0;
        end else begin
            if (npu_fehler) fehler <= 1;
            if (laden_b)    zeiger <= zeiger + 1;
            if (rechnet)    takte  <= takte + 1;

            case (zustand)
                WARTEN: begin
                    byte_nr  <= 0;
                    summe    <= 0;
                    pause    <= 0;
                    zeiger   <= 0;
                    lade_nr  <= 0;
                    lese_nr  <= 0;
                    sende_nr <= 0;
                    schicht  <= 0;
                    block    <= 0;
                    if (rx_gueltig) begin
                        case (rx_zahl)
                            "?": begin
                                kurz    <= netz_da ? "J" : "N";
                                zustand <= ANTWORT;
                            end
                            "W": begin
                                netz_da   <= 0;
                                ziffer_da <= 0;
                                fehler    <= 0;
                                zustand   <= NETZ;
                            end
                            "B": begin
                                ziffer_da <= 0;
                                fehler    <= 0;
                                takte     <= 0;
                                zustand   <= BILDER;
                            end
                            default: ;                          // unbekannt: nichts tun
                        endcase
                    end
                end

                // Bytes vom Mac einsammeln
                NETZ, BILDER: begin
                    pause <= pause + 1;
                    if (rx_gueltig) begin
                        pause   <= 0;
                        byte_nr <= byte_nr + 1;
                        wort    <= wort_neu;
                        summe   <= summe + rx_zahl;
                        if (zustand == NETZ)
                            case (byte_nr)                      // Einstellungen: faktor, faktor, schieben
                                0: faktor[0][7:0]  <= rx_zahl;
                                1: faktor[0][15:8] <= rx_zahl;
                                2: schieben[0]     <= rx_zahl[4:0];
                                3: faktor[1][7:0]  <= rx_zahl;
                                4: faktor[1][15:8] <= rx_zahl;
                                5: schieben[1]     <= rx_zahl[4:0];
                                default: ;
                            endcase
                        if (zustand == NETZ && byte_nr == NETZ_BYTES - 1) begin
                            netz_da <= 1;
                            kurz    <= summe + rx_zahl;
                            zustand <= ANTWORT;
                        end
                        if (zustand == BILDER && byte_nr == BILDER_BYTES - 1)
                            zustand <= LADE_B;
                    end else if (&pause) begin                  // zu lange nichts gekommen
                        fehler  <= 1;
                        zustand <= WARTEN;
                    end
                end

                // Schicht 2: Ergebnisse von Schicht 1 in den Input Buffer
                LADE_A: begin
                    lade_nr <= lade_nr + 1;
                    if (lade_nr == K - 1) begin
                        lade_nr <= 0;
                        zustand <= LADE_B;
                    end
                end

                // Gewichte vom ersten Block in den Weight Buffer
                LADE_B: begin
                    lade_nr <= lade_nr + 1;
                    if (lade_nr == K - 1) zustand <= STARTEN;
                end

                STARTEN: begin
                    lade_nr <= 0;
                    lese_nr <= 0;
                    zustand <= RECHNEN;
                end

                // NPU rechnet. Gleichzeitig: nächste Gewichte laden, alte Ergebnisse holen
                RECHNEN: begin
                    if (laden_b) lade_nr <= lade_nr + 1;
                    if (holen)   lese_nr <= lese_nr + 1;
                    if (npu_fertig) begin
                        lese_nr <= 0;
                        if (block == letzter_block) zustand <= REST;
                        else begin
                            block   <= block + 1;
                            zustand <= STARTEN;
                        end
                    end
                end

                // Ergebnisse vom letzten Block holen
                REST: begin
                    lese_nr <= lese_nr + 1;
                    if (lese_nr == 16) begin
                        lese_nr <= 0;
                        lade_nr <= 0;
                        block   <= 0;
                        schicht <= 1;
                        if (schicht) zustand <= SENDE_LESE;
                        else         zustand <= LADE_A;
                    end
                end

                // Antwort mit einem Byte
                ANTWORT: if (tx_frei) zustand <= WARTEN;

                // Antwort mit 46 Bytes. Der Speicher braucht einen Takt, deshalb zwei Zustände
                SENDE_LESE: zustand <= SENDE;

                SENDE: if (tx_frei) begin
                    if (sende_nr < 40 && (sende_nr < 4 || ausgang > $signed(groesste[sende_nr[1:0]]))) begin
                        groesste[sende_nr[1:0]] <= ausgang;             // neuer größter Ausgang
                        ziffer[sende_nr[1:0]]   <= sende_nr[5:2];       // gehört zu dieser Ziffer
                    end
                    if (sende_nr == 40) ziffer_da <= 1;
                    sende_nr <= sende_nr + 1;
                    if (sende_nr == 45) zustand <= WARTEN;
                    else                zustand <= SENDE_LESE;
                end

                default: zustand <= WARTEN;
            endcase
        end
    end

endmodule
