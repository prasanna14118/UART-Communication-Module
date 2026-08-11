`timescale 1ns/1ps

module uart_tb;

    reg        clk, rst;
    reg        tx_start;
    reg  [7:0] tx_data;
    wire         tx_line, tx_busy, tx_done;
    wire [7:0]  rx_data;
    wire         rx_done, rx_busy, framing_error;

    integer pass_count = 0;
    integer fail_count = 0;

    // Using small clock/baud values purely for fast simulation
    uart_top #(
        .CLK_FREQ(1000),
        .BAUD_RATE(100)
    ) dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_line(tx_line),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .rx_line(tx_line),      // loopback: TX feeds directly into RX
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy),
        .framing_error(framing_error)
    );

    always #5 clk = ~clk;   // 100MHz-equivalent sim clock

    task send_byte;
        input [7:0] data;
        input [8*24:1] tname;
        begin
            @(posedge clk);
            tx_data  = data;
            tx_start = 1'b1;
            @(posedge clk);
            tx_start = 1'b0;

            wait (rx_done == 1'b1);
            #1;
            if (rx_data === data && framing_error === 1'b0) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s | sent=%b received=%b framing_error=%b", tname, data, rx_data, framing_error);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | sent=%b received=%b (expected match) framing_error=%b", tname, data, rx_data, framing_error);
            end

            wait (tx_busy == 1'b0);
            #100;
        end
    endtask

    initial begin
        $dumpfile("uart_tb.vcd");
        $dumpvars(0, uart_tb);

        clk = 0;
        rst = 1;
        tx_start = 0;
        tx_data = 8'd0;

        #20 rst = 0;
        #50;

        send_byte(8'b10101010, "Byte 0xAA");
        send_byte(8'b00000000, "Byte 0x00");
        send_byte(8'b11111111, "Byte 0xFF");
        send_byte(8'b01000001, "Byte 'A' (0x41)");

        $display("--------------------------------------------------");
        $display("Total: %0d tests, %0d passed, %0d failed", pass_count + fail_count, pass_count, fail_count);
        $finish;
    end

endmodule