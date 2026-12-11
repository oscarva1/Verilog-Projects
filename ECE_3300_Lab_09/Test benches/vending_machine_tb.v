`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 04:27:10 PM
// Design Name: 
// Module Name: vending_machine_tb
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


module vending_machine_tb;

    reg clk;
    reg reset_n;
    reg c5, c10, c25;
    reg item_taken;

    wire dispense;
    wire r5, r10, r20;
    wire [5:0] total;
    wire [5:0] change;

    integer errors;

    vending_machine_fsm DUT (
        .clk(clk),
        .reset_n(reset_n),
        .c5(c5),
        .c10(c10),
        .c25(c25),
        .item_taken(item_taken),
        .dispense(dispense),
        .r5(r5),
        .r10(r10),
        .r20(r20),
        .total(total),
        .change(change)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Insert a nickel
    task nickel;
    begin
        @(negedge clk);
        c5 = 1;
        @(negedge clk);
        c5 = 0;
    end
    endtask

    // Insert a dime
    task dime;
    begin
        @(negedge clk);
        c10 = 1;
        @(negedge clk);
        c10 = 0;
    end
    endtask

    // Insert a quarter
    task quarter;
    begin
        @(negedge clk);
        c25 = 1;
        @(negedge clk);
        c25 = 0;
    end
    endtask

    // Confirm item collected
    task take_item;
    begin
        @(negedge clk);
        item_taken = 1;
        @(negedge clk);
        item_taken = 0;
        repeat(2) @(negedge clk);
    end
    endtask

    // Verify outputs
    task check_result;
        input [5:0] expected_total;
        input [5:0] expected_change;
        input expected_dispense;
        input expected_r5;
        input expected_r10;
        input expected_r20;
    begin
        @(negedge clk);

        if (total !== expected_total ||
            change !== expected_change ||
            dispense !== expected_dispense ||
            r5 !== expected_r5 ||
            r10 !== expected_r10 ||
            r20 !== expected_r20) begin

            $display("FAIL at time %0t", $time);
            $display("Expected total=%0d change=%0d",
                     expected_total, expected_change);
            $display("Actual total=%0d change=%0d",
                     total, change);
            errors = errors + 1;
        end
        else begin
            $display("PASS: total=%0d change=%0d",
                     total, change);
        end
    end
    endtask

    initial begin
        reset_n = 0;
        c5 = 0;
        c10 = 0;
        c25 = 0;
        item_taken = 0;
        errors = 0;

        repeat(3) @(negedge clk);
        reset_n = 1;

        // TEST 1: Quarter = 25 cents
        $display("TEST 1: 25 cents");
        quarter();
        check_result(25, 0, 1, 0, 0, 0);
        take_item();
        check_result(0, 0, 0, 0, 0, 0);

        // TEST 2: 10 + 10 + 5 = 25
        $display("TEST 2: 10 + 10 + 5");
        dime();
        dime();
        nickel();
        check_result(25, 0, 1, 0, 0, 0);
        take_item();

        // TEST 3: 10 + 10 + 10 = 30
        $display("TEST 3: 30 cents");
        dime();
        dime();
        dime();
        check_result(30, 5, 1, 1, 0, 0);
        take_item();

        // TEST 4: 10 + 25 = 35
        $display("TEST 4: 35 cents");
        dime();
        quarter();
        check_result(35, 10, 1, 0, 1, 0);
        take_item();

        // TEST 5: 10 + 10 + 25 = 45
        $display("TEST 5: 45 cents");
        dime();
        dime();
        quarter();
        check_result(45, 20, 1, 0, 0, 1);
        take_item();

        // TEST 6: 5 + 10 + 25 = 40
        $display("TEST 6: 40 cents");
        nickel();
        dime();
        quarter();
        check_result(40, 15, 1, 1, 1, 0);
        take_item();

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
