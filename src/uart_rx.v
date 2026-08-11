module uart_rx (
    input  wire       clk,
    input  wire       rst,
    input  wire       baud_tick,      // should tick at 16x baud rate for mid-bit sampling in real design; simplified here to 1x baud tick
    input  wire       rx_line,
    output reg  [7:0] rx_data,
    output reg          rx_done,
    output reg          rx_busy,
    output reg          framing_error
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [2:0] bit_index;
    reg [7:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state         <= IDLE;
            rx_data       <= 8'd0;
            rx_done       <= 1'b0;
            rx_busy       <= 1'b0;
            framing_error <= 1'b0;
            bit_index     <= 3'd0;
            shift_reg     <= 8'd0;
        end else begin
            rx_done <= 1'b0;

            case (state)
                IDLE: begin
                    framing_error <= 1'b0;
                    if (rx_line == 1'b0) begin  // start bit detected
                        rx_busy   <= 1'b1;
                        bit_index <= 3'd0;
                        state     <= START;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        state <= DATA;          // confirmed start bit, begin sampling data
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        shift_reg[bit_index] <= rx_line;
                        if (bit_index == 3'd7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1'b1;
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        rx_data       <= shift_reg;
                        rx_done       <= 1'b1;
                        rx_busy       <= 1'b0;
                        framing_error <= (rx_line != 1'b1);  // stop bit should be high
                        state         <= IDLE;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule