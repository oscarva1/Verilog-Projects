`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 07:00:48 PM
// Design Name: 
// Module Name: morse_application_top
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

module morse_application_top #(
    parameter integer UNIT_CYCLES = 5_000_000,
    parameter integer DEBOUNCE_CYCLES = 2_000_000,
    parameter integer SCAN_DIV = 100_000
)(
    input wire clk,
    input wire reset_n,
    input wire b,

    output wire [6:0] sseg,
    output wire [7:0] AN,
    output wire DP,

    output wire dot,
    output wire dash,
    output wire lg,
    output wire wg,

    output wire [4:0] text_bits,
    output wire [2:0] count
);

    // =====================================
    // Internal Signals
    // =====================================

    wire clean_b;
    wire shift;

    // =====================================
    // XOR Gate
    // =====================================

    assign shift = dot ^ dash;

    // =====================================
    // Push Button Debouncer
    // =====================================

    button #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)
    ) BTN (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(b),
        .debounced(clean_b),
        .p_edge(),
        .n_edge(),
        ._edge()
    );

    // =====================================
    // Morse Decoder
    // =====================================

    morse_decoder #(
        .UNIT_CYCLES(UNIT_CYCLES)
    ) DEC (
        .clk(clk),
        .reset_n(reset_n),
        .b(clean_b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    // =====================================
    // 5-bit Shift Register
    // Dot  = 0
    // Dash = 1
    // =====================================

    shift_register_5bit SHIFT (
        .clk(clk),
        .reset_n(reset_n),
        .shift(shift),
        .SI(dash),
        .Q(text_bits)
    );

    // =====================================
    // 3-bit UDL Counter
    // Reset after five Morse elements
    // =====================================

    udl_counter #(
        .BITS(3)
    ) CNT (
        .clk(clk),
        .reset_n(reset_n),
        .enable(shift),
        .up(1'b1),
        .load(count == 3'd4),
        .D(3'd0),
        .Q(count)
    );

    // =====================================
    // Seven Segment Display Driver
    // =====================================

    seven_segment_driver #(
        .SCAN_DIV(SCAN_DIV)
    ) DISP (
        .clk(clk),
        .reset_n(reset_n),
        .text_bits(text_bits),
        .count(count),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

endmodule
