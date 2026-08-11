module uart_top #(
    parameter CLK_FREQ  = 50_000_000,
    parameter BAUD_RATE = 9600
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output wire         tx_line,
    output wire         tx_busy,
    output wire         tx_done,
    input  wire        rx_line,
    output wire [7:0]  rx_data,
    output wire         rx_done,
    output wire         rx_busy,
    output wire         framing_error
);

    wire baud_tick;

    baud_rate_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_baud (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    uart_tx u_tx (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_line(tx_line),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    uart_rx u_rx (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .rx_line(rx_line),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy),
        .framing_error(framing_error)
    );

endmodule