# Module Interfaces

## uart_top
| Port | Direction | Width | Description |
|---|---|---|---|
| clk | input | 1 | System clock |
| rst | input | 1 | Synchronous reset |
| tx_start | input | 1 | Pulse to begin transmitting tx_data |
| tx_data | input | 8 | Byte to transmit |
| tx_line | output | 1 | Serial output line |
| tx_busy | output | 1 | High while transmission in progress |
| tx_done | output | 1 | One-cycle pulse when transmission completes |
| rx_line | input | 1 | Serial input line |
| rx_data | output | 8 | Last received byte |
| rx_done | output | 1 | One-cycle pulse when a byte is fully received |
| rx_busy | output | 1 | High while receiving a byte |
| framing_error | output | 1 | High if stop bit was invalid |

## baud_rate_generator
Generates a one-cycle `baud_tick` pulse at the configured baud rate, derived from `CLK_FREQ / BAUD_RATE`.