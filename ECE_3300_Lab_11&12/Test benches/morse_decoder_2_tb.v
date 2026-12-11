`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:44:17 AM
// Design Name: 
// Module Name: morse_decoder_2_tb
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


module morse_decoder_2_tb;

    // Simulation parameters
    localparam UNIT = 20;

    // Inputs
    reg clk;
    reg reset_n;
    reg b;

    // Outputs
    wire dot;
    wire dash;
    wire lg;
    wire wg;

    // Test counters
    integer dots;
    integer dashes;
    integer letter_gaps;
    integer word_gaps;
    integer errors;

    // Device Under Test
    morse_decoder_2 #(
        .TIMER_FINAL_VALUE(UNIT - 1)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Generate Morse symbol
    task send_symbol;
        input integer units;
        begin
            @(negedge clk);
            b = 1'b1;

            repeat (units * UNIT)
                @(negedge clk);

            b = 1'b0;
        end
    endtask

    // Monitor decoder outputs
    always @(posedge clk)
    begin
        if (reset_n)
        begin
            if (dot)
            begin
                dots = dots + 1;
                $display("DOT detected at %t", $time);
            end

            if (dash)
            begin
                dashes = dashes + 1;
                $display("DASH detected at %t", $time);
            end

            if (lg)
            begin
                letter_gaps = letter_gaps + 1;
                $display("LETTER GAP detected at %t", $time);
            end

            if (wg)
            begin
                word_gaps = word_gaps + 1;
                $display("WORD GAP detected at %t", $time);
            end
        end
    end

    // Test stimulus
    initial
    begin
        reset_n = 0;
        b = 0;

        dots = 0;
        dashes = 0;
        letter_gaps = 0;
        word_gaps = 0;
        errors = 0;

        repeat (5) @(negedge clk);
        reset_n = 1;

        repeat (UNIT) @(negedge clk);

        // Test Morse letter A: dot-dash

        // Dot
        send_symbol(1);

        // Intra-symbol gap
        repeat (UNIT) @(negedge clk);

        // Dash
        send_symbol(3);

        // Wait for letter and word gaps
        repeat (8 * UNIT) @(negedge clk);

        // Verify results
        if (dots != 1)
            errors = errors + 1;

        if (dashes != 1)
            errors = errors + 1;

        if (letter_gaps != 1)
            errors = errors + 1;

        if (word_gaps != 1)
            errors = errors + 1;

        $display("-----------------------------");
        $display("Dots        = %0d", dots);
        $display("Dashes      = %0d", dashes);
        $display("Letter gaps = %0d", letter_gaps);
        $display("Word gaps   = %0d", word_gaps);
        $display("Errors      = %0d", errors);
        $display("-----------------------------");

        if (errors == 0)
            $display("ALL MORSE DECODER TESTS PASSED");
        else
            $display("MORSE DECODER TEST FAILED");

        $finish;
    end

endmodule