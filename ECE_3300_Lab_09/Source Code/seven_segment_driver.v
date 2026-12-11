`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 04:19:20 PM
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


module seven_segment_driver(
    input clk,
    input reset_n,
    input [5:0] total,
    input [5:0] change,
    output reg [6:0] seg,
    output reg [7:0] an,
    output dp
);

    // Refresh counter for multiplexing
    reg [16:0] refresh_counter;

    // Current digit to display
    reg [3:0] digit;

    // Decimal digits for total and change
    wire [3:0] total_tens;
    wire [3:0] total_ones;
    wire [3:0] change_tens;
    wire [3:0] change_ones;

    // Convert binary values into decimal digits
    assign total_tens  = total / 10;
    assign total_ones  = total % 10;

    assign change_tens = change / 10;
    assign change_ones = change % 10;

    // Turn off decimal point
    assign dp = 1'b1;

    // Refresh counter
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            refresh_counter <= 17'd0;
        else
            refresh_counter <= refresh_counter + 1'b1;
    end

    // Select which digit is displayed
    always @(*)
    begin
        an = 8'b11111111;
        digit = 4'd0;

        case (refresh_counter[16:15])

            // Rightmost digit: Change ones
            2'b00:
            begin
                an = 8'b11111110;
                digit = change_ones;
            end

            // Change tens
            2'b01:
            begin
                an = 8'b11111101;
                digit = change_tens;
            end

            // Total ones
            2'b10:
            begin
                an = 8'b11111011;
                digit = total_ones;
            end

            // Total tens
            2'b11:
            begin
                an = 8'b11110111;
                digit = total_tens;
            end

            default:
            begin
                an = 8'b11111111;
                digit = 4'd0;
            end

        endcase
    end

    // BCD to seven-segment decoder
    // Active-low display: abcdefg
    always @(*)
    begin
        case (digit)

            4'd0: seg = 7'b0000001;
            4'd1: seg = 7'b1001111;
            4'd2: seg = 7'b0010010;
            4'd3: seg = 7'b0000110;
            4'd4: seg = 7'b1001100;
            4'd5: seg = 7'b0100100;
            4'd6: seg = 7'b0100000;
            4'd7: seg = 7'b0001111;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0000100;

            default: seg = 7'b1111111;

        endcase
    end

endmodule