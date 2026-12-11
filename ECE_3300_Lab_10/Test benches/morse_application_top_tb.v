`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 07:21:14 PM
// Design Name: 
// Module Name: morse_application_top_tb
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


module morse_application_top_tb;

    // ---------------------------------
    // Inputs
    // ---------------------------------
    reg clk;
    reg reset_n;
    reg b;

    // ---------------------------------
    // Outputs
    // ---------------------------------
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    wire dot;
    wire dash;
    wire lg;
    wire wg;

    wire [4:0] text_bits;
    wire [2:0] count;

    // ---------------------------------
    // Simulation Parameters
    // ---------------------------------
    localparam integer U = 100;

    integer errors;

    // ---------------------------------
    // 100 MHz Clock
    // ---------------------------------
    always #5 clk = ~clk;

    // ---------------------------------
    // Device Under Test
    // ---------------------------------
    morse_application_top #(
        .UNIT_CYCLES(U),
        .DEBOUNCE_CYCLES(2),
        .SCAN_DIV(4)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),

        .sseg(sseg),
        .AN(AN),
        .DP(DP),

        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg),

        .text_bits(text_bits),
        .count(count)
    );

    // ---------------------------------
    // Send Morse Symbol
    // 1 unit = Dot
    // 3 units = Dash
    // ---------------------------------
    task send_morse;
        input integer units;
        begin
            @(negedge clk);
            b = 1'b1;

            repeat(units * U)
                @(negedge clk);

            b = 1'b0;

            // Wait for symbol detection
            repeat(2 * U)
                @(negedge clk);
        end
    endtask

    // ---------------------------------
    // Check Expected Results
    // ---------------------------------
    task check_result;
        input [4:0] expected_bits;
        input [2:0] expected_count;
        begin
            repeat(3)
                @(negedge clk);

            $display("--------------------------");
            $display("Time = %0t", $time);
            $display("Shift Register = %b",
                     text_bits);
            $display("Counter = %0d",
                     count);

            if (text_bits === expected_bits &&
                count === expected_count)
            begin
                $display("TEST PASSED");
            end
            else
            begin
                $display("TEST FAILED");
                $display("Expected bits = %b",
                         expected_bits);
                $display("Expected count = %0d",
                         expected_count);
                errors = errors + 1;
            end
        end
    endtask

    // ---------------------------------
    // Main Test Sequence
    // ---------------------------------
    initial
    begin
        clk = 0;
        reset_n = 0;
        b = 0;
        errors = 0;

        // Initialize system
        repeat(10)
            @(negedge clk);

        reset_n = 1;

        repeat(10)
            @(negedge clk);

        // =========================
        // TEST 1: DOT
        // =========================
        $display("TEST 1: DOT");

        send_morse(1);

        check_result(
            5'b00000,
            3'd1
        );

        // =========================
        // TEST 2: DASH
        // =========================
        $display("TEST 2: DASH");

        send_morse(3);

        check_result(
            5'b00001,
            3'd2
        );

        // =========================
        // TEST 3: DOT
        // =========================
        $display("TEST 3: DOT");

        send_morse(1);

        check_result(
            5'b00010,
            3'd3
        );

        // =========================
        // TEST 4: DASH
        // =========================
        $display("TEST 4: DASH");

        send_morse(3);

        check_result(
            5'b00101,
            3'd4
        );

        // =========================
        // TEST 5: DASH
        // =========================
        $display("TEST 5: DASH");

        send_morse(3);

        check_result(
            5'b01011,
            3'd0
        );

        // =========================
        // TEST 6: RESET
        // =========================
        $display("TEST 6: RESET");

        @(negedge clk);
        reset_n = 0;

        repeat(10)
            @(negedge clk);

        check_result(
            5'b00000,
            3'd0
        );

        // =========================
        // FINAL RESULTS
        // =========================
        $display("==========================");
        $display("MORSE APPLICATION RESULTS");
        $display("==========================");

        if (errors == 0)
        begin
            $display("ALL TESTS PASSED");
        end
        else
        begin
            $display("TOTAL FAILED TESTS = %0d",
                     errors);
        end

        $display("SIMULATION COMPLETE");

        $finish;
    end

endmodule
