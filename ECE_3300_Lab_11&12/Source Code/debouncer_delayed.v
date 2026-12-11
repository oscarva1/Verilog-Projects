`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:08:53 AM
// Design Name: 
// Module Name: debouncer_delayed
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


module debouncer_delayed #(
    parameter DEBOUNCE_FINAL = 1_999_999
)(
    input clk,
    input reset_n,
    input noisy,
    output debounced
);

    wire timer_done;
    wire timer_reset;

    // Debouncer finite state machine
    debouncer_delayed_fsm FSM0 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(noisy),
        .timer_done(timer_done),
        .timer_reset(timer_reset),
        .debounced(debounced)
    );

    // 20 ms debounce timer
    timer_parameter #(
        .FINAL_VALUE(DEBOUNCE_FINAL)
    ) T0 (
        .clk(clk),
        .reset_n(reset_n & ~timer_reset),
        .enable(~timer_reset),
        .done(timer_done)
    );

endmodule