module baud_rate_generator #(
    parameter CLK_FREQ  = 50_000_000,
    parameter BAUD_RATE = 9600
)(
    input  wire clk,
    input  wire rst,
    output reg  baud_tick        // 1-cycle pulse at the baud rate
);

    localparam integer DIVISOR = CLK_FREQ / BAUD_RATE;
    reg [31:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count    <= 0;
            baud_tick <= 1'b0;
        end else if (count == DIVISOR - 1) begin
            count    <= 0;
            baud_tick <= 1'b1;
        end else begin
            count    <= count + 1'b1;
            baud_tick <= 1'b0;
        end
    end

endmodule