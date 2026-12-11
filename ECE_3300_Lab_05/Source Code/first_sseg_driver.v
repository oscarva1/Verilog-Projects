`timescale 1ns / 1ps

module first_sseg_driver(
    input [2:0] active_digit,
    input [3:0] num,
    input DP_ctrl,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
);

    wire [0:7] decoded_digit;

    // 3-to-8 decoder
    decoder_generic #(
        .N(3)
    ) DECODER (
        .w(active_digit),
        .en(1'b1),
        .y(decoded_digit)
    );

    // Active-low digit enables
    assign AN[0] = ~decoded_digit[0];
    assign AN[1] = ~decoded_digit[1];
    assign AN[2] = ~decoded_digit[2];
    assign AN[3] = ~decoded_digit[3];
    assign AN[4] = ~decoded_digit[4];
    assign AN[5] = ~decoded_digit[5];
    assign AN[6] = ~decoded_digit[6];
    assign AN[7] = ~decoded_digit[7];

    // HEX-to-seven-segment decoder
    hex2sseg HEX (
        .hex(num),
        .sseg(sseg)
    );

    assign DP = ~DP_ctrl;

endmodule