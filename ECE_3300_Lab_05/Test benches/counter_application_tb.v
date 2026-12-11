`timescale 1ns / 1ps

module counter_application_tb;

    reg clk;
    reg reset_n;
    reg BTNU;
    reg BTND;
    reg BTNC;
    reg [7:0] SW;

    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    counter_application UUT (
        .clk(clk),
        .reset_n(reset_n),
        .BTNU(BTNU),
        .BTND(BTND),
        .BTNC(BTNC),
        .SW(SW),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset_n = 0;
        BTNU = 0;
        BTND = 0;
        BTNC = 0;
        SW = 8'd0;

        // Reset
        #30;
        reset_n = 1;

        // Test 1: Count up
        #30;
        BTNU = 1;
        #100;
        BTNU = 0;

        // Test 2: Count down
        #100;
        BTND = 1;
        #100;
        BTND = 0;

        // Test 3: Load 25
        #100;
        SW = 8'd25;
        BTNC = 1;
        #100;
        BTNC = 0;

        // Test 4: Increment to 26
        #100;
        BTNU = 1;
        #100;
        BTNU = 0;

        // Test 5: Decrement to 25
        #100;
        BTND = 1;
        #100;
        BTND = 0;

        // Test 6: Load 255
        #100;
        SW = 8'd255;
        BTNC = 1;
        #100;
        BTNC = 0;

        // Test 7: Wrap around 255 -> 0
        #100;
        BTNU = 1;
        #100;
        BTNU = 0;

        // Test 8: Reset to 0
        #100;
        reset_n = 0;
        #30;
        reset_n = 1;

        #100;
        $finish;
    end

endmodule
