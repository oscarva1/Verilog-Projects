`timescale 1ns / 1ps

module accumulator(

    input clk,

    // Reset button
    input reset_n,

    // Down pushbutton
    input BTND,

    // SW3-SW0
    input [3:0] x,

    // SW15
    // 0 = Add
    // 1 = Subtract
    input add_sub,

    output [6:0] sseg,
    output [7:0] AN,
    output DP

);

    // Current accumulator value
    wire [3:0] Q;

    // Result from adder/subtractor
    wire [3:0] sum;

    // Adder status
    wire carry_out;
    wire overflow;

    // Single-cycle load signal
    wire load;


    // ============================================================
    // PUSHBUTTON CONDITIONING
    //
    // BTND → synchronizer/debouncer/edge detector
    // ============================================================

    button BUTTON_LOAD (
        .clk(clk),
        .in(BTND),
        .out(load)
    );


    // ============================================================
    // ADDER / SUBTRACTOR
    //
    // Q = previous accumulator value
    // X = SW3-SW0
    //
    // add_sub = 0 → Q + X
    // add_sub = 1 → Q - X
    // ============================================================

    adder_subtractor #(.n(4)) ADD_SUB (
        .x(Q),
        .y(x),

        .add_n(add_sub),

        .s(sum),

        .c_out(carry_out),
        .overflow(overflow)
    );


    // ============================================================
    // ACCUMULATOR REGISTER
    //
    // When BTND generates load:
    //
    // Q ← sum
    //
    // Therefore Q feeds back into the next calculation.
    // ============================================================

    simple_register_load_reset #(.N(4)) ACC_REGISTER (
        .clk(clk),

        .load(load),
        .reset_n(reset_n),

        .I(sum),

        .Q(Q)
    );


    // ============================================================
    // DISPLAY ACCUMULATOR VALUE
    // ============================================================

    hex2sseg DISPLAY (
        .hex(Q),
        .sseg(sseg)
    );


    // Enable one display digit
    assign AN = 8'b11111110;

    // Decimal point OFF
    assign DP = 1'b1;


endmodule