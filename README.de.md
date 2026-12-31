# npu-4x4-matlab-to-fpga: eigene 4×4-NPU, vom Training bis zum FPGA

[English](README.md) | **Deutsch**

Eine kleine NPU (Neural Processing Unit) mit 4 × 4 = 16 Recheneinheiten. Sie erkennt handgeschriebene Ziffern und läuft auf einem Digilent Basys 3. Das Projekt geht den ganzen Weg: Netz trainieren, auf int8 runden, Schaltung in SystemVerilog, Test auf dem FPGA und Chip-Layout in Sky130.

![Die NPU auf dem Basys 3: gemalte Ziffern erscheinen auf der Anzeige](00_Dokumentation/bilder/npu_demo.gif)

Links wird mit der Maus gemalt, das Board rechnet und zeigt die letzten vier Ziffern an. Das GIF läuft etwas schneller als in echt. [Ganzes Video, 1 Minute](00_Dokumentation/bilder/npu_demo.mp4), auch mit Ziffern, die falsch erkannt werden.

![Aufbau der NPU](00_Dokumentation/bilder/aufbau_npu.png)

**Ausführlich:** [Projektbericht als PDF](00_Dokumentation/Bericht/NPU_Bericht.pdf), 10 Seiten ([LaTeX-Quelle](00_Dokumentation/Bericht/NPU_Bericht.tex))

## Ergebnisse

| Was | Ergebnis |
|---|---|
| Netz | 400 Eingänge → 32 Neuronen (ReLU) → 10 Ziffern, Gewichte in int8 |
| Genauigkeit | 97,03 % von 10.000 MNIST-Testbildern, mit int8 wie in der NPU gerechnet |
| Test auf dem echten Board | 1000 Bilder, alle 10.000 Ausgänge gleich wie in MATLAB, 963 Ziffern richtig |
| Geschwindigkeit | 4025 Takte für 4 Bilder, bei 25 MHz also 161 µs (ohne Übertragung per USB) |
| FPGA (xc7a35t) | 18 DSP48E1, 9 RAMB18E1, etwa 1300 Flipflops, Timing bis etwa 95 MHz |
| Layout der NPU (Sky130) | 0,80 × 1,36 mm, 40 MHz in allen neun geprüften Fällen |
| Layout mit 108 Pads | 2,73 × 2,74 mm, LVS stimmt überein |

## Der Weg

| Schritt | Ordner | Inhalt |
|---|---|---|
| 1. Training | [01_Training](01_Training) | Netz trainieren und auf int8 runden, nur mit normalem MATLAB |
| 2. Rechenmodell | [02_MATLAB](02_MATLAB) | Referenz für die Schaltung, Testwerte, 4×4-Raster, Simulink, Programme für das Board |
| 3. Schaltung | [03_SystemVerilog](03_SystemVerilog) | die NPU und 13 Testbenches |
| 4. Erstes Layout | [04_Layout](04_Layout) | eine einzelne MAC-Einheit in Sky130 |
| 5. FPGA | [05_FPGA](05_FPGA) | UART, Steuerung, Anzeige und fertige Bitdatei für das Basys 3 |
| 6. Layout der NPU | [06_Layout_NPU](06_Layout_NPU) | ganze NPU mit zwei SRAM-Blöcken |
| 7. GDS | [07_GDSII](07_GDSII) | Ablage für die fertige Layout-Datei der NPU |
| 8. Layout mit Pads | [08_Layout_Pads](08_Layout_Pads) | ganzer Chip mit Pad-Rahmen, DRC und LVS |

### Training

![So lernt das Netz](00_Dokumentation/bilder/training.png)

### Aufbau der Schaltung

- **Datenfluss:** output-stationary. Eingaben wandern nach rechts, Gewichte nach unten, die Summe bleibt in der Zelle.
- **Eine Zelle:** int8 × int8, 32-Bit-Summe. Oben in der Hierarchie: `npu.sv` → `rechenkern.sv` → `mac_array.sv` → `pe.sv` → `mac_unit.sv`.
- **Danach:** ReLU, Quantizer (32 Bit → 8 Bit mit Runden), Output Buffer.
- **Auslastung:** 74 % der Recheneinheiten, 1105 Takte pro Bild. Laden und Rechnen laufen gleichzeitig.

### So wird geprüft

MATLAB rechnet jedes Ergebnis vor. Dieselben Testwerte laufen durch die Simulation, durch die Netzliste und durch das echte Board. Zusätzlich gibt es absichtlich falsche Schaltungen (`03_SystemVerilog/test/fehler`), um zu zeigen, dass die Tests Fehler finden.

### Layout

![Chip mit Pads](00_Dokumentation/bilder/chip_mit_pads.png)

## Selbst ausprobieren

**Schaltung simulieren** (braucht Icarus Verilog):

```bash
bash 03_SystemVerilog/alle_tests.sh
```

**Ganzes Board simulieren**, 100 Bilder über die UART:

```bash
bash 05_FPGA/test_board.sh
```

**Auf das Basys 3 laden:**

```bash
cd 05_FPGA
openFPGALoader -b basys3 npu_board.bit
```

**Bitdatei selbst bauen** (braucht openXC7 in `~/openxc7`):

```bash
cd 05_FPGA
bash baue.sh npu_board npu_board.sv steuerung.sv uart_ein.sv uart_aus.sv siebensegment.sv \
    ../03_SystemVerilog/npu.sv $(sed 's#^#../03_SystemVerilog/#' ../03_SystemVerilog/teile.f)
```

**MATLAB:** erst `start` ausführen, dann zum Beispiel:

| Befehl | Was passiert |
|---|---|
| `trainiere_netz`, danach `runde_netz` | trainiert neu und überschreibt die gespeicherten Gewichte |
| `teste_board` | schickt 100 Bilder an das Board und vergleicht mit MATLAB |
| `teste_board("simulation", 4)` | dasselbe ohne Board |
| `male_ziffer("board")` | Ziffer mit der Maus malen, das Board erkennt sie |

Beim ersten Mal lädt `lade_mnist.m` die MNIST-Bilder aus dem Internet.

Das **4×4-Raster** zum Nachvollziehen liegt in `02_MATLAB/3_Raster` (Start: `test_raster`) und als Schaltbild in `02_MATLAB/4_Simulink` (`daten_laden`, dann `raster_echt_sim.slx`). Beide benutzen ein eigenes, einfacheres Netz aus `02_MATLAB/daten` und laufen in ihrem eigenen Ordner.

## Grenzen

- Das Layout ist nicht gefertigt. Es fehlen zum Beispiel Schutzring, Füllmetall und die Endprüfung der Fabrik.
- DRC: Aus den eigenen Leitungen kommen 0 Meldungen. In den fertigen Pads aus dem Sky130-Paket meldet KLayout 1755 Stellen.
- Im heißen Fall sind 161 Signale langsamer als empfohlen. Die Zeitreserve bleibt trotzdem positiv.
- Das ursprüngliche Ziel von 200 MHz im Chip schafft dieser Aufbau nicht.

## Werkzeuge

MATLAB und Simulink R2026b, Icarus Verilog, Verilator, Yosys, openXC7, openFPGALoader, LibreLane mit Sky130, KLayout.

Entstanden mit Unterstützung von Claude (KI-Assistent).
