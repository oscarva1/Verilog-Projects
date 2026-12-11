`timescale 1ns / 1ps

// Complete time-multiplexed eight-digit seven-segment driver.
// Each input word is {enable, hex[3:0], dp}; dp is passed through unchanged.
module sseg_driver #(
    parameter integer FINAL_VALUE = 199_999
) (
    input        clk,
    input        reset_n,
    input  [5:0] i0,
    input  [5:0] i1,
    input  [5:0] i2,
    input  [5:0] i3,
    input  [5:0] i4,
    input  [5:0] i5,
    input  [5:0] i6,
    input  [5:0] i7,
    output [6:0] sseg,
    output [7:0] AN,
    output       DP
);

    wire scan_tick;
    wire [2:0] scan_digit;
    wire [5:0] selected_word;
    wire [0:7] one_hot;
    genvar digit;

    timer_parameter #(.FINAL_VALUE(FINAL_VALUE)) scan_timer (
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),
        .done(scan_tick)
    );

    // done is an enable pulse, not a derived clock.
    udl_counter #(.BITS(3)) scan_counter (
        .clk(clk),
        .reset_n(reset_n),
        .enable(scan_tick),
        .up(1'b1),
        .load(1'b0),
        .D(3'b000),
        .Q(scan_digit)
    );

    mux_8x1_6bit digit_mux (
        .i0(i0),
        .i1(i1),
        .i2(i2),
        .i3(i3),
        .i4(i4),
        .i5(i5),
        .i6(i6),
        .i7(i7),
        .select(scan_digit),
        .y(selected_word)
    );

    decoder_generic #(.N(3)) anode_decoder (
        .w(scan_digit),
        .en(selected_word[5]),
        .y(one_hot)
    );

    hex2sseg segment_decoder (
        .hex(selected_word[4:1]),
        .sseg(sseg)
    );

    generate
        for (digit = 0; digit < 8; digit = digit + 1) begin : gen_anodes
            assign AN[digit] = ~one_hot[digit];
        end
    endgenerate

    assign DP = selected_word[0];

endmodule
