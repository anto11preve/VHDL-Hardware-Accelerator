# Custom Hardware Accelerator for 1D Convolution
### Logic Design (Reti Logiche) Final Project | Politecnico di Milano

> **Language:** VHDL
> **Synthesis Tool:** Xilinx Vivado Webpack (2016.1)
> **Target FPGA:** Artix-7 (xc7a200tfbg484-1)
> **Grade:** 29/30

## Overview
This repository contains the RTL (Register-Transfer Level) VHDL description of a custom hardware accelerator developed for the Logic Design course. The module implements a dynamic 1D differential filter (convolution) on a sequence of 8-bit signed data stored in an external asynchronous RAM. 

The system dynamically switches between a 3-tap and a 5-tap filter, performing parallel Multiply-Accumulate (MAC) operations, hardware-efficient normalization, and data clamping to prevent integer overflow.

## Synthesis & Performance Results
The design was highly optimized for both speed and area, vastly outperforming the baseline specification requirements (Minimum clock period: 20 ns / 50 MHz). 

* **Maximum Operating Frequency:** ~142 MHz
* **Worst Negative Slack (WNS):** +12.966 ns (Target: 20.000 ns)
* **Minimum Period:** 7.034 ns
* **Area Footprint:** Extremely lightweight.
  * Slice LUTs: 742 (0.55%)
  * Slice Registers (Flip Flops): 349 (0.13%)
  * **Latches Inferred: 0** (Confirming a strictly synchronous, hazard-free FSMD implementation).

## Architectural Design
The architecture follows a strict **Finite State Machine with Datapath (FSMD)** paradigm, completing the computation with a temporal complexity of $2K + 24$ clock cycles (where $K$ is the number of input words).

### 1. The Datapath
* **Shift Registers:** Dual 7-stage 8-bit shift registers buffer input data and filter coefficients.
* **Parallel MAC Units:** Seven parallel signed multipliers compute products simultaneously, feeding a 19-bit accumulator.
* **Hardware-Efficient Normalization:** Normalization is performed via a custom Shift-and-Add network (avoiding expensive hardware dividers).
* **Saturation Logic:** A combinational block clamps the final output strictly within the 8-bit boundaries ([-128, 127]).

### 2. The Finite State Machine (FSM)
The control unit is an optimized Moore FSM (~30 states) that manages memory protocols, dynamic routing for 3/5-tap filters, and the arithmetic pipeline stages.

## Documentation
The detailed technical report, including architecture diagrams and post-synthesis analysis, is available in the `/doc` folder. 
*Note: The report is written in Italian as per original course requirements.*

## Authors
* Antonio Prevedello
* Emanuele Viani