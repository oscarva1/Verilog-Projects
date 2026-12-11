`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:59:04 AM
// Design Name: 
// Module Name: synchronizer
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


module synchronizer #(
    parameter STAGES = 2
)(
    input clk,
    input reset_n,
    input D,
    output Q
);

    // Synchronizer register
    (* ASYNC_REG = "TRUE" *)
    reg [STAGES-1:0] Q_reg;

    // Sequential logic
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            Q_reg <= 0;
        else
            Q_reg <= (Q_reg >> 1) |
                     ({{STAGES-1{1'b0}}, D}
                     << (STAGES-1));
    end

    // Synchronized output
    assign Q = Q_reg[0];

endmodule