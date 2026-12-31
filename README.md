# npu-4x4-matlab-to-fpga: a 4×4 NPU, from training to FPGA

**English** | [Deutsch](README.de.md)

A small neural processing unit (NPU) with 4 × 4 = 16 multiply-accumulate units. It recognises handwritten digits and runs on a Digilent Basys 3. The project covers the full path: training the network, quantising it to int8, RTL design in SystemVerilog, testing on the FPGA, and a chip layout in Sky130.

![The NPU on the Basys 3: digits drawn with the mouse appear on the display](00_Dokumentation/bilder/npu_demo.gif)

The digit is drawn with the mouse on the left, the board computes the result and shows the last four digits. The GIF is slightly sped up. [Full video, 1 minute](00_Dokumentation/bilder/npu_demo.mp4), including digits that were recognised incorrectly.

## Results

| What | Result |
|---|---|
| Network | 400 inputs → 32 neurons (ReLU) → 10 digits, int8 weights |
| Accuracy | 97.03 % on 10,000 MNIST test images, computed in int8 as in the NPU |
| Test on the real board | 1,000 images, all 10,000 outputs identical to MATLAB, 963 digits correct |
| Speed | 4,025 cycles for 4 images, which is 161 µs at 25 MHz (excluding USB transfer) |
| FPGA (xc7a35t) | 18 DSP48E1, 9 RAMB18E1, about 1,300 flip-flops, timing met up to about 95 MHz |
| NPU layout (Sky130) | 0.80 × 1.36 mm, 40 MHz in all nine corners checked |
| Layout with 108 pads | 2.73 × 2.74 mm, LVS clean |

The layout has not been manufactured.

**More detail (in German):** [project report as PDF](00_Dokumentation/Bericht/NPU_Bericht.pdf), 10 pages.

## Repository structure

Folder names, code comments and program output are in German.

| Step | Folder | Contents |
|---|---|---|
| 1. Training | [01_Training](01_Training) | training and int8 quantisation, in plain MATLAB |
| 2. Reference model | [02_MATLAB](02_MATLAB) | bit-accurate model, test vectors, 4×4 array, Simulink models, board tools |
| 3. RTL | [03_SystemVerilog](03_SystemVerilog) | the NPU and 13 testbenches |
| 4. First layout | [04_Layout](04_Layout) | a single MAC unit in Sky130 |
| 5. FPGA | [05_FPGA](05_FPGA) | UART, control logic, display and ready-to-use bitstream for the Basys 3 |
| 6. NPU layout | [06_Layout_NPU](06_Layout_NPU) | the complete NPU with two SRAM macros |
| 7. GDS | [07_GDSII](07_GDSII) | place for the finished NPU layout file (not in Git because of its size) |
| 8. Layout with pads | [08_Layout_Pads](08_Layout_Pads) | full chip with pad ring, DRC and LVS |

## Architecture

```mermaid
flowchart LR
    CTRL[Controller<br/>5-state FSM]
    IB[Input buffer<br/>512 x 32 bit] --> CORE[4x4 systolic array<br/>with input skew]
    WB[Weight buffer<br/>512 x 32 bit] --> CORE
    CORE --> RELU[ReLU] --> Q[Quantiser<br/>32 bit to 8 bit] --> OB[Output buffer<br/>16 results]
    CTRL -.-> IB
    CTRL -.-> WB
    CTRL -.-> RELU
```

- **Dataflow:** output-stationary. Inputs move right, weights move down, and the sums stay in the cells. One pass computes 4 neurons for 4 images.
- **Processing element:** int8 × int8 with a 32-bit accumulator. Hierarchy: `npu.sv` → `rechenkern.sv` (core) → `mac_array.sv` → `pe.sv` → `mac_unit.sv`.
- **Quantiser:** multiply by a 16-bit factor, add half, shift right, saturate to −128 … 127. No divider is needed.
- **Utilisation:** 74 % of the MAC units, 1,105 cycles per image including loading. The next weights are loaded while the current block is computing.

### Training

![Training progress: test images, learned weights and accuracy](00_Dokumentation/bilder/training.png)

## Verification

MATLAB is the reference at every stage. The same trained network and test images run through RTL simulation, simulation of the synthesised netlist, and the real board.

| Testbench | What it checks |
|---|---|
| `tb_mac_vergleich` | 1,025 test vectors, including 25 pairs of boundary values |
| `tb_matrizen` | 200 matrix pairs from MATLAB |
| `tb_quantizer` | 1,215 vectors for rounding and saturation |
| `tb_npu` | two layers with random weights, 176 results |
| `tb_ziffern` | the trained network, 100 images with 1,000 outputs |
| `tb_npu_board` | the same 100 images over UART, including an interrupted transfer |

Eight deliberately broken modules in `03_SystemVerilog/test/fehler` were used to show that the tests do find errors.

## Layout

![Chip with pad ring](00_Dokumentation/bilder/chip_mit_pads.png)

## Try it yourself

**Simulate the RTL** (needs Icarus Verilog):

```bash
bash 03_SystemVerilog/alle_tests.sh
```

**Simulate the whole board**, 100 images over UART:

```bash
bash 05_FPGA/test_board.sh
```

**Load it onto the Basys 3:**

```bash
cd 05_FPGA
openFPGALoader -b basys3 npu_board.bit
```

**Build the bitstream** (needs openXC7 in `~/openxc7`):

```bash
cd 05_FPGA
bash baue.sh npu_board npu_board.sv steuerung.sv uart_ein.sv uart_aus.sv siebensegment.sv \
    ../03_SystemVerilog/npu.sv $(sed 's#^#../03_SystemVerilog/#' ../03_SystemVerilog/teile.f)
```

**MATLAB:** run `start` first, then for example:

| Command | What it does |
|---|---|
| `trainiere_netz`, then `runde_netz` | retrains the network and overwrites the stored weights |
| `teste_board` | sends 100 images to the board and compares with MATLAB |
| `teste_board("simulation", 4)` | the same with a simulated board |
| `male_ziffer("board")` | draw a digit with the mouse, the board recognises it |

`lade_mnist.m` downloads the MNIST images on first use.

The 4×4 array can also be followed step by step in `02_MATLAB/3_Raster` (run `test_raster`) and as Simulink models in `02_MATLAB/4_Simulink` (run `daten_laden`, then open `raster_echt_sim.slx`). Both use a separate, simpler network from `02_MATLAB/daten` and must be run from their own folder.

## Limitations

- The chip has not been fabricated. A seal ring, metal fill and the foundry's final checks are among the missing steps.
- DRC: 0 violations from the project's own wiring. KLayout reports 1,755 markers inside the ready-made Sky130 pads.
- At the slow corner of the padded chip, 161 signals exceed the recommended slew limit. Timing slack stays positive.
- The original goal of 200 MHz on silicon is not reached with this architecture.
- The network only knows MNIST-style handwriting. In the video, 9 of 12 hand-drawn digits are recognised.

## Tools

MATLAB and Simulink R2026b, Icarus Verilog, Verilator, Yosys, openXC7, openFPGALoader, LibreLane with Sky130, KLayout, Magic.

Built with the help of Claude (AI assistant).
