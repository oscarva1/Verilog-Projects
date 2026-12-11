`timescale 1ns / 1ps

module reg_file_tb;

    reg clk;
    reg WE;

    reg [6:0] address_w;
    reg [6:0] address_r;

    reg [3:0] data_w;

    wire [3:0] data_r;


    reg_file #(
        .N(7),
        .BITS(4)
    ) UUT (
        .clk(clk),
        .WE(WE),

        .address_w(address_w),
        .address_r(address_r),

        .data_w(data_w),
        .data_r(data_r)
    );


    // Generate clock
    initial
    begin
        clk = 1'b0;

        forever #5 clk = ~clk;
    end


    initial
    begin

        WE = 0;

        address_w = 0;
        address_r = 0;

        data_w = 0;

        #20;


        // ========================================================
        // TEST 1
        // Write A into register 5
        // ========================================================

        address_w = 7'd5;
        data_w = 4'hA;
        WE = 1;

        #10;

        WE = 0;

        #10;


        // Read register 5
        // Expected: data_r = A

        address_r = 7'd5;

        #20;


        // ========================================================
        // TEST 2
        // Write 7 into register 20
        // ========================================================

        address_w = 7'd20;
        data_w = 4'h7;
        WE = 1;

        #10;

        WE = 0;

        #10;


        // Read register 20
        // Expected: data_r = 7

        address_r = 7'd20;

        #20;


        // ========================================================
        // TEST 3
        // Go back to register 5
        //
        // Expected: A should still be stored
        // ========================================================

        address_r = 7'd5;

        #20;


        // ========================================================
        // TEST 4
        // Read register 20 again
        //
        // Expected: 7
        // ========================================================

        address_r = 7'd20;

        #20;


        $finish;

    end

endmodule