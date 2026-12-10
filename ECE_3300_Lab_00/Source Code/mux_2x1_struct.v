`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/03/2026 01:12:48 PM
// Design Name: 
// Module Name: mux_2x1_struct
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


module mux_2x1_struct(
input x, y, s,
output m
);
wire ns, a0, a1; // internal nets between the gates
not g0(ns, s); // ns = ~s
and g1(a0, x, ns); // a0 = x & ~s
and g2(a1, y, s); // a1 = y & s
or g3(m, a0, a1); // m = a0 | a1
endmodule
