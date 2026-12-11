`timescale 1ns / 1ps

module first_sseg_driver_test(
    input clk,
    input reset_n,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
);

    wire done;
    wire [2:0] x;

    // Timer to slow down the counter
    timer_parameter #(
        .FINAL_VALUE(12499)
    ) TIMER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),
        .done(done)
    );

    // 3-bit up counter
    udl_counter #(
        .BITS(3)
    ) COUNTER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(done),
        .up(1'b1),
        .load(1'b0),
        .D(3'b000),
        .Q(x)
    );

    // Seven-segment display driver from Lab 3
    first_sseg_driver DRIVER (
        .active_digit(x),
        .num({1'b0, x}),
        .DP_ctrl(1'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

endmodule