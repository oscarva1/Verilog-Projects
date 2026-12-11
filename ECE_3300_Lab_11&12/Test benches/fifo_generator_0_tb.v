`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:45:53 AM
// Design Name: 
// Module Name: fifo_generator_0_tb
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


module fifo_generator_0_tb;

    // Inputs
    reg clk;
    reg srst;
    reg [7:0] din;
    reg wr_en;
    reg rd_en;

    // Outputs
    wire [7:0] dout;
    wire full;
    wire empty;

    integer i;
    integer errors;

    // Device Under Test
    fifo_generator_0 DUT (
        .clk(clk),
        .srst(srst),
        .din(din),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Write task
    task write_fifo;
        input [7:0] value;

        begin
            @(negedge clk);

            din = value;
            wr_en = 1;
            rd_en = 0;

            @(negedge clk);

            wr_en = 0;
        end
    endtask

    // Read and verify task
    task read_fifo;
        input [7:0] expected_value;

        begin
            @(negedge clk);

            if (empty || dout !== expected_value)
            begin
                errors = errors + 1;

                $display(
                    "FAIL: Expected=%h Received=%h",
                    expected_value, dout
                );
            end

            else
            begin
                $display(
                    "PASS: FIFO read %h",
                    dout
                );
            end

            rd_en = 1;
            wr_en = 0;

            @(negedge clk);

            rd_en = 0;
        end
    endtask

    initial
    begin
        srst = 1;
        din = 0;
        wr_en = 0;
        rd_en = 0;
        errors = 0;

        // Reset FIFO
        repeat (5) @(negedge clk);
        srst = 0;

        if (empty !== 1'b1)
            errors = errors + 1;

        // Test 1: Write ASCII A, B and C
        write_fifo(8'h41);
        write_fifo(8'h42);
        write_fifo(8'h43);

        // Test 2: Read in FIFO order
        read_fifo(8'h41);
        read_fifo(8'h42);
        read_fifo(8'h43);

        if (empty !== 1'b1)
            errors = errors + 1;

        // Test 3: Simultaneous read and write
        write_fifo(8'h41);

        @(negedge clk);
        din = 8'h42;
        wr_en = 1;
        rd_en = 1;

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        read_fifo(8'h42);

        if (empty !== 1'b1)
            errors = errors + 1;

        // Test 4: Fill FIFO
        for (i = 0; i < 16; i = i + 1)
        begin
            write_fifo(i);
        end

        if (full !== 1'b1)
        begin
            errors = errors + 1;
            $display("FAIL: FIFO full flag");
        end

        else
            $display("PASS: FIFO is full");

        // Test 5: Attempt overflow
        write_fifo(8'hFF);

        if (full !== 1'b1)
            errors = errors + 1;

        // Test 6: Read all 16 entries
        for (i = 0; i < 16; i = i + 1)
        begin
            read_fifo(i);
        end

        if (empty !== 1'b1)
        begin
            errors = errors + 1;
            $display("FAIL: FIFO empty flag");
        end

        else
            $display("PASS: FIFO is empty");

        // Test 7: Attempt underflow
        @(negedge clk);
        rd_en = 1;

        @(negedge clk);
        rd_en = 0;

        if (empty !== 1'b1)
            errors = errors + 1;

        $display("-----------------------------");
        $display("Total errors = %0d", errors);

        if (errors == 0)
            $display("ALL FIFO TESTS PASSED");
        else
            $display("FIFO TEST FAILED");

        $finish;
    end

endmodule