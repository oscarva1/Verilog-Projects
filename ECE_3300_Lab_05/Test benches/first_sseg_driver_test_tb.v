`timescale 1ns / 1ps

module first_sseg_driver_test_tb;

    reg clk;
    reg reset_n;

    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    // Instantiate design under test
    first_sseg_driver_test UUT (
        .clk(clk),
        .reset_n(reset_n),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset_n = 0;

        #20;
        reset_n = 1;

        #400;

        $finish;
    end

endmodule
