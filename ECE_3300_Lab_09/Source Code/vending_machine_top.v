`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 04:21:37 PM
// Design Name: 
// Module Name: vending_machine_top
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


module vending_machine_top #(
    parameter integer DEBOUNCE_COUNT = 2000000
)(
    input clk,
    input reset,
    input c5,
    input c10,
    input c25,
    input item_taken,

    output dispense,
    output r5,
    output r10,
    output r20,

    output [6:0] seg,
    output [7:0] an,
    output dp
);

    // Active-low reset
    wire reset_n;
    assign reset_n = ~reset;

    // Debounced button pulses
    wire c5_pulse;
    wire c10_pulse;
    wire c25_pulse;
    wire item_pulse;

    // Vending machine values
    wire [5:0] total;
    wire [5:0] change;

    //====================================
    // Nickel Button - 5 cents
    //====================================
    coin_button #(
        .DEBOUNCE_COUNT(DEBOUNCE_COUNT)
    ) B0 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(c5),
        .pulse(c5_pulse)
    );

    //====================================
    // Dime Button - 10 cents
    //====================================
    coin_button #(
        .DEBOUNCE_COUNT(DEBOUNCE_COUNT)
    ) B1 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(c10),
        .pulse(c10_pulse)
    );

    //====================================
    // Quarter Button - 25 cents
    //====================================
    coin_button #(
        .DEBOUNCE_COUNT(DEBOUNCE_COUNT)
    ) B2 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(c25),
        .pulse(c25_pulse)
    );

    //====================================
    // Item Taken Button
    //====================================
    coin_button #(
        .DEBOUNCE_COUNT(DEBOUNCE_COUNT)
    ) B3 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(item_taken),
        .pulse(item_pulse)
    );

    //====================================
    // Vending Machine FSM Controller
    //====================================
    vending_machine_fsm FSM0 (
        .clk(clk),
        .reset_n(reset_n),

        .c5(c5_pulse),
        .c10(c10_pulse),
        .c25(c25_pulse),
        .item_taken(item_pulse),

        .dispense(dispense),
        .r5(r5),
        .r10(r10),
        .r20(r20),

        .total(total),
        .change(change)
    );

    //====================================
    // Seven-Segment Display Driver
    //====================================
    seven_segment_driver DISPLAY0 (
        .clk(clk),
        .reset_n(reset_n),

        .total(total),
        .change(change),

        .seg(seg),
        .an(an),
        .dp(dp)
    );

endmodule
