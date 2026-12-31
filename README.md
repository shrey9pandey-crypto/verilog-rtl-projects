# Verilog RTL Projects

Hands-on RTL design and self-checking verification progression.

| # | Project | Status | Folder |
| :- | :--- | :--- | :--- |
| 1 | 7-Segment Display Decoder | Done | `01_seven_segment_decoder/` |
| 2 | 8-bit ALU | Planned | — |
| 3 | 4-bit Binary Counter | Planned | — |
| 4 | Traffic Light Controller (FSM) | Planned | — |
| 5 | UART Transmitter (Tx) | Planned | — |

## Project 1: 7-Segment Display Decoder
- **Output polarity:** Active-low (`0` = ON, `1` = OFF), bus order `{a, b, c, d, e, f, g}`
- **Run simulation (Icarus Verilog):**
  ```bash
  cd 01_seven_segment_decoder
  iverilog -g2005 -o sim.vvp hex_to_7seg.v tb_hex_to_7seg.v
  vvp sim.vvp