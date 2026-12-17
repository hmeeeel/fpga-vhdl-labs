# FPGA Digital Design Labs (VHDL / Basys 3)

Laboratory works in digital circuit design implemented in VHDL for the **Digilent Basys 3** board (AMD/Xilinx Artix-7, Vivado).

## Labs Overview

### [Lab 1 — Combinational Logic & FPGA Basics](lab_1/)
Introduction to VHDL and Vivado on Basys 3 (Variant 24): outputting a constant binary value (`2B4C`) to LEDs, routing switches to LEDs, transforming an input vector with Boolean operations (`68` → `BE`), structural implementation of a minimized 4-variable logic function, a 6-bit ALU (`nand`, subtraction, 3-bit rotate left, `xor`), and a `7421` to `Excess-3` code converter (behavioral, structural on `mux2`/inverters, and delay-annotated simulation in `lab_1/7_task/delay/`).

### [Lab 2 — Combinational Logic & Delay Modeling](lab_2/)
Hierarchical structural design of a cascadable 3-bit magnitude comparator (`A > B`, `A = B`, `A < B`), a 16-cell cross-coupled inverter bistable array for power-up state observation, and a controllable NAND bistable element (RS latch).

### [Lab 3 — Sequential Logic & Memory Units](lab_3/)
Behavioral and structural sequential circuits with testbenches: a D flip-flop with asynchronous reset, a parameterized register and 1R1W register file, a configurable frequency divider, an 8-bit Galois LFSR pseudo-random generator, a PWM controller for LED brightness control, and a multi-port 2R1W register file with write-to-read forwarding.

### [Lab 4 — Finite State Machines](lab_4/)
Design and synthesis of digital FSMs (Variant 11): a graph-based sequence counter (`B → F → D → A → B → C → E → B → D → A`) in behavioral and gate-level forms, an adaptive intersection traffic light controller with automatic and manual modes, a 4-floor elevator controller, and a button-sequence access control FSM with a 3-error deadlock state and admin unlock.

### [Lab 5 — Microprogrammed Control Units](lab_5/)
ROM-based microprogrammed automata (Variant 25): a cyclic microcommand generator, a bidirectional counter-driven version (`DIR`), a vertical microprogrammed FSM with conditional branching on input `X`, and a horizontal microprogrammed FSM with an embedded `pCE` clock-enable bit supporting programmable pause cycles.

### [Lab 6 — SRAM PUF on Basys 3](lab_6/)
Physical implementation and statistical evaluation of a 256×32 (8192-cell / 1 KB) cross-coupled inverter SRAM PUF array on Basys 3. Includes a custom 115200 8N1 UART transmitter with FIFO, a microprogrammed FSM array reader, a `DEADBEEF` test mode, automated JTAG reconfiguration and UART capture tools (`reboot50.tcl`, `capture.py`), an interactive Plotly/Colab analysis notebook, and experimental datasets (`result/`).
