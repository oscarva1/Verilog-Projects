`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/24/2026 01:30:10 PM
// Design Name: 
// Module Name: Prior_encoder_test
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

module Prior_encoder_test(
    input  wire [15:0] SW,
    output wire [6:0]  sseg,
    output wire [7:0]  AN,
    output wire        DP
);

    wire [3:0] hex;
    wire valid;

    priority_encoder_generic #(
        .N(16)
    ) encoder_unit (
        .w(SW),
        .z(valid),
        .y(hex)
    );

    hex2sseg convertor_unit (
        hex,
        sseg
    );

    assign AN = 8'b11111110;
    assign DP = 1'b1;

endmodule
