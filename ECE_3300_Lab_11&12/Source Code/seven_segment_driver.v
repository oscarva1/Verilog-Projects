`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:37:26 AM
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
    parameter SCAN_FINAL = 199_999
)(
    input clk,
    input reset_n,
    input [7:0] data,
    input enable,

    output [6:0] sseg,
    output reg [7:0] AN,
    output DP
);

    // Internal signals
    wire scan_tick;
    reg digit_select;
    reg [3:0] hex_digit;

    // Display scanning timer
    timer_parameter #(
        .FINAL_VALUE(SCAN_FINAL)
    ) SCAN_TIMER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),
        .done(scan_tick)
    );

    // Alternate between the two digits
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            digit_select <= 1'b0;

        else if (scan_tick)
            digit_select <= ~digit_select;
    end

    // Digit selection and anode control
    always @(*)
    begin
        // Default: disable all digits
        AN = 8'b11111111;
        hex_digit = 4'b0000;

        if (enable)
        begin
            case (digit_select)

                // Rightmost digit
                1'b0:
                begin
                    AN = 8'b11111110;
                    hex_digit = data[3:0];
                end

                // Second rightmost digit
                1'b1:
                begin
                    AN = 8'b11111101;
                    hex_digit = data[7:4];
                end

                default:
                begin
                    AN = 8'b11111111;
                    hex_digit = 4'b0000;
                end

            endcase
        end
    end

    // Hexadecimal to seven-segment decoder
    hex2sseg HEX_DECODER (
        .hex(hex_digit),
        .sseg(sseg)
    );

    // Disable decimal point
    assign DP = 1'b1;

endmodule