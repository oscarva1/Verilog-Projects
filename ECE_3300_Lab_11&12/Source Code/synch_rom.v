`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:07:18 AM
// Design Name: 
// Module Name: synch_rom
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


module synch_rom (
    input clk,
    input [7:0] addr,
    output reg [7:0] data
);

    // 256 x 8-bit ROM memory
    (* rom_style = "block" *)
    reg [7:0] rom [0:255];

    // Initialize ROM with Morse-to-ASCII lookup table
    initial
    begin
        $readmemh("morse2ascii_lut.mem", rom);
    end

    // Synchronous ROM read operation
    always @(posedge clk)
    begin
        data <= rom[addr];
    end

endmodule
