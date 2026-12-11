`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:06:17 AM
// Design Name: 
// Module Name: morse_decoder_2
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


module morse_decoder_2 #(
    parameter TIMER_FINAL_VALUE = 19_999_999
)(
    input clk,
    input reset_n,
    input b,

    output reg dot,
    output reg dash,
    output reg lg,
    output reg wg
);

    // Timing parameters
    localparam UNIT = TIMER_FINAL_VALUE + 1;

    localparam DOT_DASH_THRESHOLD = 2 * UNIT;
    localparam LETTER_GAP = 3 * UNIT;
    localparam WORD_GAP = 7 * UNIT;

    localparam BITS = $clog2(WORD_GAP + 1);

    // Internal registers
    reg [BITS-1:0] count;

    reg b_previous;
    reg active;
    reg letter_sent;
    reg word_sent;

    // Button edge detection
    wire b_pedge;
    wire b_nedge;

    assign b_pedge = b & ~b_previous;
    assign b_nedge = ~b & b_previous;

    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
        begin
            count <= 0;

            b_previous <= 1'b0;
            active <= 1'b0;

            letter_sent <= 1'b0;
            word_sent <= 1'b0;

            dot <= 1'b0;
            dash <= 1'b0;
            lg <= 1'b0;
            wg <= 1'b0;
        end

        else
        begin
            // Store previous button state
            b_previous <= b;

            // Default outputs:
            // Each detection lasts one clock cycle
            dot <= 1'b0;
            dash <= 1'b0;
            lg <= 1'b0;
            wg <= 1'b0;

            // Button pressed
            if (b_pedge)
            begin
                count <= 1;
                active <= 1'b1;

                letter_sent <= 1'b0;
                word_sent <= 1'b0;
            end

            // Button released
            else if (b_nedge)
            begin
                if (active)
                begin
                    // Determine dot or dash
                    if (count < DOT_DASH_THRESHOLD)
                        dot <= 1'b1;
                    else
                        dash <= 1'b1;
                end

                // Begin measuring gap duration
                count <= 0;

                letter_sent <= 1'b0;
                word_sent <= 1'b0;
            end

            // Button held down
            else if (b)
            begin
                // Prevent counter overflow
                if (count < WORD_GAP)
                    count <= count + 1'b1;
            end

            // Button released: measure gap
            else if (active)
            begin
                if (count < WORD_GAP)
                    count <= count + 1'b1;

                // Letter gap detection
                if ((count >= LETTER_GAP - 1)
                    && !letter_sent)
                begin
                    lg <= 1'b1;
                    letter_sent <= 1'b1;
                end

                // Word gap detection
                if ((count >= WORD_GAP - 1)
                    && !word_sent)
                begin
                    wg <= 1'b1;
                    word_sent <= 1'b1;

                    // Stop until next button press
                    active <= 1'b0;
                end
            end
        end
    end

endmodule
