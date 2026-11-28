# Single-Port & Dual-Port RAM System (SystemVerilog / FPGA)

A dual-mode memory subsystem implemented in SystemVerilog for the **Intel DE1-SoC (Cyclone V)** FPGA. The design integrates a custom-built 32x3 single-port RAM and an M10K-backed 32x3 dual-port RAM on a single clock domain, allowing real-time mode switching via `SW[9]` with full memory isolation between both arrays.

## Key Features
* **Custom Single-Port 32x3 RAM (`task2`):** Synthesizable multidimensional-array RTL implementation supporting write-through (new-data) reads and manual clocking via `KEY0`.
* **Dual-Port 32x3 RAM (`task3` / `ram32x3port2`):** Quartus M10K IP block initialized via `ram32x3.mif`, supporting simultaneous independent read and write operations.
* **Single-Clock-Domain Enable Logic (`clk_enable` & `add_counter`):** Generates a 1-cycle enable pulse synchronized to `CLOCK_50` by edge-detecting a divided clock, incrementing the 5-bit read address (0–31 wrap-around) once per second without introducing multi-clock domain hazards.
* **Metastability Protection (`meta_stability`):** 2-flip-flop synchronizer on the asynchronous reset button (`KEY3`) to prevent metastability.
* **7-Segment Hex Interface (`seg7`):** Dynamically maps active addresses, input data, and output data across `HEX5`–`HEX0`.

## System Architecture

![Top-Level Block Diagram](docs/block_diagram.png)

### Hardware I/O Mapping (`DE1-SoC`)
| Signal | Pin / Resource | Mode | Description |
| :--- | :--- | :--- | :--- |
| `clk` | `CLOCK_50` | Both | 50 MHz system clock |
| `toggle` | `SW[9]` | Both | `0` = 1-Port RAM, `1` = 2-Port RAM |
| `address` / `w_add` | `SW[8:4]` | Both | 5-bit shared address (1-Port) or write address (2-Port) |
| `data_in` | `SW[3:1]` | Both | 3-bit input data |
| `write` | `SW[0]` | Both | Write enable signal |
| `clk_manual` | `KEY0` | 1-Port | Manual clock input for 1-Port RAM |
| `reset` | `KEY3` | 2-Port | Synchronized reset for the 1 Hz read-address counter |
| `HEX5`–`HEX4` | On-board 7-Seg | Both | Displays address / write address in hex |
| `HEX3`–`HEX2` | On-board 7-Seg | 2-Port | Displays auto-incrementing read address (off in 1-Port mode) |
| `HEX1` / `HEX0` | On-board 7-Seg | Both | Displays `data_in` (`HEX1`) and `data_out` (`HEX0`) |

## Verification (ModelSim)

The dual-port memory module and integrated `DE1_SoC` top-level system were verified in ModelSim:

* **Dual-Port RAM (`task3`):** Verified `.mif` memory initialization, simultaneous read/write operations to independent addresses, and same-address read-during-write behavior.
  ![Dual-Port RAM Waveform](docs/task3_waveform.png)

* **Top-Level Integration (`DE1_SoC`):** Verified `SW[9]` mode toggling between the 1-Port (`task2`) and 2-Port (`task3`) RAMs, confirming that `HEX3`–`HEX2` remain off in 1-Port mode and dynamically display the auto-incrementing read address in 2-Port mode alongside `HEX5`–`HEX4` (address) and `HEX1`–`HEX0` (data).
  ![DE1_SoC Top-Level Waveform](docs/de1_soc_waveform.png)

## Synthesis Results (Quartus Prime)
| Resource | Usage |
| :--- | :--- |
| **Target Device** | Cyclone V (`5CGXFC7C7F23C8`) |
| **Logic Utilization (ALMs)** | 40 / 56,480 (< 1%) |
| **Total Registers** | 37 |
| **Total Block Memory Bits** | 192 / 7,024,640 (< 1%) |
| **Total Pins** | 67 / 268 (25%) |

## Repository Structure
```text
├── rtl/    # Synthesizable SystemVerilog/Verilog modules (task2, task3, meta_stability, clk_enable, add_counter, seg7, DE1_SoC)
├── tb/     # ModelSim testbenches and .do simulation scripts
└── docs/   # Top-level block diagram and ModelSim waveforms
