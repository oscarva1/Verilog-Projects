`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:03:31 AM
// Design Name: 
// Module Name: timer_input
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


module timer_input #(
    parameter BITS = 11
)(
    input clk,
    input reset_n,
    input enable,
    input [BITS-1:0] FINAL_VALUE,
    output done
);

    // Counter register
    reg [BITS-1:0] Q_reg;

    // Sequential counter logic
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            Q_reg <= 0;

        else if (enable)
        begin
            if (done)
                Q_reg <= 0;
            else
                Q_reg <= Q_reg + 1'b1;
        end
    end

    // Timer completion signal
    assign done = (Q_reg == FINAL_VALUE);

endmodule