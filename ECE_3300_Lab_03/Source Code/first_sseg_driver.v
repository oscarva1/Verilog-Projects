`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/24/2026 02:53:14 PM
// Design Name: 
// Module Name: first_sseg_driver
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module first_sseg_driver(
    input  wire [2:0] active_digit,
    input  wire [3:0] num,
    input  wire       DP_ctrl,

    output wire [6:0] sseg,
    output wire [7:0] AN,
    output wire       DP
);

    // The provided decoder uses the range [0:7]
    wire [0:7] digit_select;

    // Convert num into seven-segment signals
    hex2sseg converter_unit (
        num,
        sseg
    );

    // 3-to-8 decoder selects the active digit
    decoder_generic #(
        .N(3)
    ) decoder_unit (
        .w(active_digit),
        .en(1'b1),
        .y(digit_select)
    );

    // Decoder outputs are active-high, but the board's
    // anodes are active-low, so invert every output.
    assign AN[0] = ~digit_select[0];
    assign AN[1] = ~digit_select[1];
    assign AN[2] = ~digit_select[2];
    assign AN[3] = ~digit_select[3];
    assign AN[4] = ~digit_select[4];
    assign AN[5] = ~digit_select[5];
    assign AN[6] = ~digit_select[6];
    assign AN[7] = ~digit_select[7];

    // DP is active-low:
    // DP_ctrl = 1 turns the decimal point on.
    assign DP = ~DP_ctrl;

endmodule