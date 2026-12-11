`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/07/2021 05:52:15 PM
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
    parameter integer DEBOUNCE_CYCLES = 2_000_000
)(
    input wire clk,
    input wire reset_n,
    input wire noisy,

    output reg debounced,
    output wire p_edge,
    output wire n_edge,
    output wire _edge
);

    localparam integer WIDTH =
        (DEBOUNCE_CYCLES < 2) ? 1 :
        $clog2(DEBOUNCE_CYCLES);

    reg sync_0;
    reg sync_1;
    reg previous;
    reg [WIDTH-1:0] counter;

    // Synchronizer
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n) begin
            sync_0 <= 0;
            sync_1 <= 0;
        end
        else begin
            sync_0 <= noisy;
            sync_1 <= sync_0;
        end
    end

    // Debouncer
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n) begin
            counter <= 0;
            debounced <= 0;
        end

        else if (sync_1 == debounced) begin
            counter <= 0;
        end

        else if (counter == DEBOUNCE_CYCLES-1) begin
            debounced <= sync_1;
            counter <= 0;
        end

        else begin
            counter <= counter + 1'b1;
        end
    end

    // Edge detection
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            previous <= 0;
        else
            previous <= debounced;
    end

    assign p_edge = debounced & ~previous;
    assign n_edge = ~debounced & previous;
    assign _edge = p_edge | n_edge;

endmodule

