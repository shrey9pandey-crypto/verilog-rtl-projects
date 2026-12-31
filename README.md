# Verilog RTL Projects

Hands-on RTL design and self-checking verification progression using Verilog-2001 and Icarus Verilog.

| # | Project | Status | Folder | Top Module |
| :- | :--- | :--- | :--- | :--- |
| 1 | 7-Segment Display Decoder | Done | `01_seven_segment_decoder/` | `hex_to_7seg` |
| 2 | 8-bit ALU | Done | `02_alu_8bit.v/` | `alu_8bit` |
| 3 | 4-bit Binary Counter | done| `03_counter_4bit/` | `counter_4bit` |
| 4 | Traffic Light Controller (FSM) | done| `04_traffic_light_fsm/` | `traffic_light_fsm` |
| 5 | UART Transmitter (Tx) | done| `05_uart_tx/` | `uart_tx` |

## Common Simulation Flow (PowerShell)
```powershell
iverilog -g2005 -o sim.vvp <design>.v <tb>.v
vvp sim.vvp
| # | Project | Status | Files | Top Module |
