`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:06:08 AM
// Design Name: 
// Module Name: shift_register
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


module shift_register (
    input clk,
    input reset_n,
    input clear,
    input shift,
    input SI,

    output reg [4:0] Q
);

    // Sequential shift register logic
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            Q <= 5'b00000;

        else if (clear)
            Q <= 5'b00000;

        else if (shift)
            Q <= {Q[3:0], SI};
    end

endmodule
