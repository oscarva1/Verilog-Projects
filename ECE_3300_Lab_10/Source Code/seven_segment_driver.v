`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 07:10:43 PM
// Design Name: 
// Module Name: seven_segment_driver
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


module seven_segment_driver #(
    parameter integer SCAN_DIV = 100_000
)(
    input wire clk,
    input wire reset_n,
    input wire [4:0] text_bits,
    input wire [2:0] count,

    output reg [6:0] sseg,
    output reg [7:0] AN,
    output wire DP
);

    // Clock divider for display multiplexing
    localparam integer W =
        (SCAN_DIV < 2) ? 1 : $clog2(SCAN_DIV);

    reg [W-1:0] divider;
    reg [2:0] digit;
    reg [3:0] hex;

    // ----------------------------------
    // Display scanning counter
    // ----------------------------------
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n) begin
            divider <= 0;
            digit <= 0;
        end

        else if (divider == SCAN_DIV-1) begin
            divider <= 0;
            digit <= digit + 1'b1;
        end

        else begin
            divider <= divider + 1'b1;
        end
    end

    // ----------------------------------
    // Select seven-segment digit
    // ----------------------------------
    always @(*)
    begin
        AN = 8'b11111111;
        hex = 4'hF;

        case (digit)

            // Shift register bit 0
            3'd0: begin
                AN = 8'b11111110;
                hex = {3'b000, text_bits[0]};
            end

            // Shift register bit 1
            3'd1: begin
                AN = 8'b11111101;
                hex = {3'b000, text_bits[1]};
            end

            // Shift register bit 2
            3'd2: begin
                AN = 8'b11111011;
                hex = {3'b000, text_bits[2]};
            end

            // Shift register bit 3
            3'd3: begin
                AN = 8'b11110111;
                hex = {3'b000, text_bits[3]};
            end

            // Shift register bit 4
            3'd4: begin
                AN = 8'b11101111;
                hex = {3'b000, text_bits[4]};
            end

            // Blank digit 5
            3'd5: begin
                AN = 8'b11111111;
                hex = 4'hF;
            end

            // Blank digit 6
            3'd6: begin
                AN = 8'b11111111;
                hex = 4'hF;
            end

            // Display Morse counter
            3'd7: begin
                AN = 8'b01111111;
                hex = {1'b0, count};
            end

            default: begin
                AN = 8'b11111111;
                hex = 4'hF;
            end

        endcase

        // ----------------------------------
        // Seven-segment decoder
        // Active-low outputs
        // ----------------------------------
        case (hex)

            4'h0: sseg = 7'b0000001;
            4'h1: sseg = 7'b1001111;
            4'h2: sseg = 7'b0010010;
            4'h3: sseg = 7'b0000110;
            4'h4: sseg = 7'b1001100;
            4'h5: sseg = 7'b0100100;
            4'h6: sseg = 7'b0100000;
            4'h7: sseg = 7'b0001111;
            4'h8: sseg = 7'b0000000;
            4'h9: sseg = 7'b0000100;

            // Blank display
            default: sseg = 7'b1111111;

        endcase
    end

    // Decimal point OFF
    assign DP = 1'b1;

endmodule
