`timescale 1ns / 1ps

module sseg_driver_test(
    input clk,
    input reset_n,

    output [6:0] sseg,
    output [7:0] AN,
    output DP
);

    sseg_driver #(
        .FINAL_VALUE(12499)
    ) DISPLAY (
        .clk(clk),
        .reset_n(reset_n),

        .I0(6'b1_0000_0), // 0
        .I1(6'b1_0001_0), // 1
        .I2(6'b1_0010_0), // 2
        .I3(6'b1_0011_0), // 3
        .I4(6'b1_0100_0), // 4
        .I5(6'b1_0101_0), // 5
        .I6(6'b1_0110_0), // 6
        .I7(6'b1_0111_0), // 7

        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

endmodule