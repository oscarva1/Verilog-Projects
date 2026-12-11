`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/10/2026 01:40:35 PM
// Design Name: 
// Module Name: simple_calc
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


module simple_calc(

    input  [3:0] x,
    input  [3:0] y,

    input  [1:0] op_sel,

    output [7:0] result,

    output carry_out,
    output overflow

);

    wire [3:0] sum;
    wire [7:0] product;

    wire [7:0] sum_extended;


    // ============================================================
    // ADDER / SUBTRACTOR
    // ============================================================

    adder_subtractor #(.n(4)) ADD_SUB (

        .x(x),
        .y(y),

        .add_n(op_sel[0]),

        .s(sum),

        .c_out(carry_out),

        .overflow(overflow)

    );


    // ============================================================
    // MULTIPLIER
    // ============================================================

    csa_multiplier MULT (

        .m(x),
        .q(y),

        .p(product)

    );


    // ============================================================
    // ZERO EXTEND 4-bit SUM TO 8 BITS
    // ============================================================

    assign sum_extended = {4'b0000, sum};


    // ============================================================
    // OUTPUT MUX
    // ============================================================

    mux_2x1_8bit RESULT_MUX (

        .d0(sum_extended),

        .d1(product),

        .sel(op_sel[1]),

        .y(result)

    );

endmodule
