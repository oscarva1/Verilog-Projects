`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 06:59:52 PM
// Design Name: 
// Module Name: morse_decoder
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


module morse_decoder #(
    parameter integer UNIT_CYCLES = 5_000_000
)(
    input wire clk,
    input wire reset_n,
    input wire b,
    output reg dot,
    output reg dash,
    output reg lg,
    output reg wg
);

localparam integer MAX_COUNT = 8 * UNIT_CYCLES;
localparam integer WIDTH = $clog2(MAX_COUNT + 1);

reg [WIDTH-1:0] duration;
reg previous_b;
reg active_letter;

always @(posedge clk or negedge reset_n)
begin
    if (!reset_n) begin
        duration <= 0;
        previous_b <= 0;
        active_letter <= 0;
        dot <= 0;
        dash <= 0;
        lg <= 0;
        wg <= 0;
    end
    else begin
        previous_b <= b;

        dot <= 0;
        dash <= 0;
        lg <= 0;
        wg <= 0;

        if (b != previous_b) begin
            if (previous_b) begin
                if (duration >= UNIT_CYCLES/2 &&
                    duration < 2*UNIT_CYCLES) begin
                    dot <= 1;
                    active_letter <= 1;
                end
                else if (duration >= 2*UNIT_CYCLES &&
                         duration < 5*UNIT_CYCLES) begin
                    dash <= 1;
                    active_letter <= 1;
                end
            end

            duration <= 1;
        end
        else if (duration < MAX_COUNT)
            duration <= duration + 1'b1;

        if (!b && !previous_b && active_letter) begin
            if (duration == 3*UNIT_CYCLES-1)
                lg <= 1;

            if (duration == 7*UNIT_CYCLES-1) begin
                wg <= 1;
                active_letter <= 0;
            end
        end
    end
end

endmodule