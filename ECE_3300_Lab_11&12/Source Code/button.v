`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:56:15 AM
// Design Name: 
// Module Name: button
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


module button #(
    parameter DEBOUNCE_FINAL = 1_999_999
)(
    input clk,
    input reset_n,
    input noisy,

    output debounced,
    output p_edge,
    output n_edge,
    output _edge
);

    wire synch_noisy;

    synchronizer #(
        .STAGES(2)
    ) SYNCH0 (
        .clk(clk),
        .reset_n(reset_n),
        .D(noisy),
        .Q(synch_noisy)
    );

    debouncer_delayed #(
        .DEBOUNCE_FINAL(DEBOUNCE_FINAL)
    ) DD0 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(synch_noisy),
        .debounced(debounced)
    );

    moore_edge_detector ED0 (
        .clk(clk),
        .reset_n(reset_n),
        .level(debounced),
        .p_edge(p_edge),
        .n_edge(n_edge),
        ._edge(_edge)
    );

endmodule