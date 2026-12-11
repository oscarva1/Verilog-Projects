`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/10/2026 01:26:49 PM
// Design Name: 
// Module Name: csa_multiplier_tb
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


module csa_multiplier_tb;

    reg  [3:0] m;
    reg  [3:0] q;

    wire [7:0] p;


    csa_multiplier uut (
        .m(m),
        .q(q),
        .p(p)
    );


    initial begin

        // Test 1
        m = 4'd0;
        q = 4'd10;
        // expected p = 0

        #10;

        // Test 2
        m = 4'd5;
        q = 4'd5;
        // expected p = 25

        #10;

        // Test 3
        m = 4'd9;
        q = 4'd5;
        // expected p = 45

        #10;

        // Test 4
        m = 4'd12;
        q = 4'd13;
        // expected p = 156

        #10;

        // Test 5
        m = 4'd15;
        q = 4'd10;
        // expected p = 150

        #10;

        $finish;

    end

endmodule
