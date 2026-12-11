`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 07:05:55 PM
// Design Name: 
// Module Name: shift_register_5bit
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


module shift_register_5bit(
    input wire clk,
    input wire reset_n,
    input wire shift,
    input wire SI,
    output reg [4:0] Q
);

always @(posedge clk or negedge reset_n)
begin
    if (!reset_n)
        Q <= 5'b00000;

    else if (shift)
        Q <= {Q[3:0], SI};
end

endmodule
