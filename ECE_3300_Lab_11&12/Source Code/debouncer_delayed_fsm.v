`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:10:57 AM
// Design Name: 
// Module Name: debouncer_delayed_fsm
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


module debouncer_delayed_fsm(
    input clk,
    input reset_n,
    input noisy,
    input timer_done,
    output timer_reset,
    output debounced
);

    // State registers
    reg [1:0] state_reg, state_next;

    // State definitions
    parameter s0 = 2'b00,
              s1 = 2'b01,
              s2 = 2'b10,
              s3 = 2'b11;

    // Sequential state register
    always @(posedge clk or negedge reset_n)
    begin
        if (~reset_n)
            state_reg <= s0;
        else
            state_reg <= state_next;
    end

    // Next state logic
    always @(*)
    begin
        state_next = state_reg;

        case (state_reg)

            // State 0: Button released
            s0:
                if (~noisy)
                    state_next = s0;
                else
                    state_next = s1;

            // State 1: Verify button press
            s1:
                if (~noisy)
                    state_next = s0;
                else if (~timer_done)
                    state_next = s1;
                else
                    state_next = s2;

            // State 2: Button pressed
            s2:
                if (~noisy)
                    state_next = s3;
                else
                    state_next = s2;

            // State 3: Verify button release
            s3:
                if (noisy)
                    state_next = s2;
                else if (~timer_done)
                    state_next = s3;
                else
                    state_next = s0;

            default:
                state_next = s0;

        endcase
    end

    // Output logic
    assign timer_reset = (state_reg == s0) |
                         (state_reg == s2);

    assign debounced = (state_reg == s2) |
                       (state_reg == s3);

endmodule