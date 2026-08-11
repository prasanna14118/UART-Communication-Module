# UART Communication Module

A UART (Universal Asynchronous Receiver/Transmitter) implemented in Verilog HDL, supporting configurable baud rate, 8-bit data frames, and framing error detection, with a loopback-tested testbench.

## Overview
This project implements a full-duplex UART with separate transmit and receive state machines, a shared baud rate generator, and a top-level module tying them together.

## Modules
| Module | File | Description |
|---|---|---|
| UART Top | `src/uart_top.v` | Top-level module combining TX, RX, and baud generator |
| Baud Rate Generator | `src/baud_rate_generator.v` | Generates timing ticks based on clock frequency and target baud rate |
| UART Transmitter | `src/uart_tx.v` | FSM: IDLE → START → DATA → STOP, sends 8 data bits LSB-first |
| UART Receiver | `src/uart_rx.v` | FSM: IDLE → START → DATA → STOP, samples incoming serial data and checks framing |

## Protocol
See `docs/protocol_overview.md` for frame format details and `docs/module_interface.md` for port-level documentation.

## Prerequisites
- [Icarus Verilog](http://iverilog.icarus.com/) (`iverilog` and `vvp`) — for simulation
- Optional: [GTKWave](http://gtkwave.sourceforge.net/) — for viewing the generated `.vcd` waveform

## Simulate with Icarus Verilog
```
iverilog -g2012 -Wall -o uart_tb.vvp testbench/uart_tb.v src/uart_top.v src/uart_tx.v src/uart_rx.v src/baud_rate_generator.v
vvp uart_tb.vvp
```

The testbench loops the TX output directly back into the RX input and verifies each transmitted byte is received correctly.

## Folder Structure

```
UART-Communication-Module/
├── src/
│   ├── uart_top.v
│   ├── uart_tx.v
│   ├── uart_rx.v
│   └── baud_rate_generator.v
├── testbench/
│   └── uart_tb.v
├── docs/
│   ├── protocol_overview.md
│   └── module_interface.md
├── .gitignore
└── README.md
```

## License
This project is open for educational and personal use. Feel free to fork and modify.