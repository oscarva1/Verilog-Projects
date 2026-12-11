`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 04:17:38 PM
// Design Name: 
// Module Name: coin_button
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


module coin_button #(
    parameter integer DEBOUNCE_COUNT = 2000000
)(
    input clk,
    input reset_n,
    input noisy,
    output reg pulse
);

    reg sync0, sync1;
    reg stable;
    reg [31:0] counter;

    // Synchronize asynchronous pushbutton input
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            sync0 <= 0;
            sync1 <= 0;
        end
        else begin
            sync0 <= noisy;
            sync1 <= sync0;
        end
    end

    // Debounce and produce one clock pulse per press
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            stable <= 0;
            counter <= 0;
            pulse <= 0;
        end
        else begin
            pulse <= 0;

            if (sync1 == stable) begin
                counter <= 0;
            end
            else if (counter >= DEBOUNCE_COUNT - 1) begin
                counter <= 0;
                stable <= sync1;

                if (sync1)
                    pulse <= 1;
            end
            else begin
                counter <= counter + 1'b1;
            end
        end
    end

endmodule