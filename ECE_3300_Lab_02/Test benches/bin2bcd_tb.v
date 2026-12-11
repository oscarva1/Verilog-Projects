`timescale 1ns / 1ps

module bin2bcd_tb;

    reg  [7:0] bin;
    wire [11:0] bcd;


    bin2bcd uut (
        .bin(bin),
        .bcd(bcd)
    );


    initial begin

        // 0 -> 000
        bin = 8'd0;
        #10;

        // 5 -> 005
        bin = 8'd5;
        #10;

        // 9 -> 009
        bin = 8'd9;
        #10;

        // 12 -> 012
        bin = 8'd12;
        #10;

        // 25 -> 025
        bin = 8'd25;
        #10;

        // 45 -> 045
        bin = 8'd45;
        #10;

        // 99 -> 099
        bin = 8'd99;
        #10;

        // 150 -> 150
        bin = 8'd150;
        #10;

        // 156 -> 156
        bin = 8'd156;
        #10;

        // 255 -> 255
        bin = 8'd255;
        #10;

        $finish;

    end

endmodule
