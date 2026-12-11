`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:00:43 AM
// Design Name: 
// Module Name: moore_edge_detector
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


module moore_edge_detector (
    input clk,
    input reset_n,
    input level,

    output p_edge,
    output n_edge,
    output _edge
);

    // State registers
    reg [1:0] state_reg, state_next;

    // State definitions
    localparam s0 = 2'b00;
    localparam s1 = 2'b01;
    localparam s2 = 2'b10;
    localparam s3 = 2'b11;

    // Sequential state register
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            state_reg <= s0;
        else
            state_reg <= state_next;
    end

    // Next state logic
    always @(*)
    begin
        state_next = state_reg;

        case (state_reg)

            // Stable low state
            s0:
                if (level)
                    state_next = s1;
                else
                    state_next = s0;

            // Positive edge detected
            s1:
                if (level)
                    state_next = s2;
                else
                    state_next = s3;

            // Stable high state
            s2:
                if (level)
                    state_next = s2;
                else
                    state_next = s3;

            // Negative edge detected
            s3:
                if (level)
                    state_next = s1;
                else
                    state_next = s0;

            default:
                state_next = s0;

        endcase
    end

    // Moore output logic
    assign p_edge = (state_reg == s1);
    assign n_edge = (state_reg == s3);
    assign _edge = p_edge | n_edge;

endmodule