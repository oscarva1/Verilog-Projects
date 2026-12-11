`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:04:38 AM
// Design Name: 
// Module Name: udl_counter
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


module udl_counter #(
    parameter BITS = 4
)(
    input clk,
    input reset_n,
    input enable,
    input up,
    input load,
    input [BITS-1:0] D,

    output reg [BITS-1:0] Q
);

    // Sequential counter logic
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            Q <= 0;

        else if (enable)
        begin
            if (load)
                Q <= D;

            else if (up)
                Q <= Q + 1'b1;

            else
                Q <= Q - 1'b1;
        end
    end

endmodule
