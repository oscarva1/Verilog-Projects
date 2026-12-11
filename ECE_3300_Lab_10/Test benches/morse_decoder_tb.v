`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 07:19:49 PM
// Design Name: 
// Module Name: morse_decoder_tb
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


module morse_decoder_tb;

    reg clk;
    reg reset_n;
    reg b;

    wire dot;
    wire dash;
    wire lg;
    wire wg;

    // Reduced time unit for simulation
    parameter U = 20;

    integer dot_count;
    integer dash_count;
    integer lg_count;
    integer wg_count;

    // 100 MHz clock
    always #5 clk = ~clk;

    // Device Under Test
    morse_decoder #(
        .UNIT_CYCLES(U)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    // Count detected Morse signals
    always @(posedge clk)
    begin
        if (!reset_n) begin
            dot_count <= 0;
            dash_count <= 0;
            lg_count <= 0;
            wg_count <= 0;
        end
        else begin
            if (dot)
                dot_count <= dot_count + 1;

            if (dash)
                dash_count <= dash_count + 1;

            if (lg)
                lg_count <= lg_count + 1;

            if (wg)
                wg_count <= wg_count + 1;
        end
    end

    // Task for sending Morse input
    task send_signal;
        input integer units;
        input value;
        begin
            @(negedge clk);
            b = value;

            repeat(units * U)
                @(negedge clk);
        end
    endtask

    initial
    begin
        clk = 0;
        reset_n = 0;
        b = 0;

        // Initialize system
        repeat(5) @(negedge clk);
        reset_n = 1;

        // ------------------------
        // TEST 1: DOT
        // ------------------------
        $display("TEST 1: DOT");

        send_signal(1, 1);
        send_signal(1, 0);

        // ------------------------
        // TEST 2: DASH
        // ------------------------
        $display("TEST 2: DASH");

        send_signal(3, 1);
        send_signal(1, 0);

        // ------------------------
        // TEST 3: LETTER GAP
        // ------------------------
        $display("TEST 3: LETTER GAP");

        send_signal(1, 1);
        send_signal(4, 0);

        // ------------------------
        // TEST 4: WORD GAP
        // ------------------------
        $display("TEST 4: WORD GAP");

        send_signal(1, 1);
        send_signal(8, 0);

        repeat(5) @(negedge clk);

        // Display results
        $display("---------------------------");
        $display("MORSE DECODER RESULTS");
        $display("---------------------------");

        $display("Dots: %0d", dot_count);
        $display("Dashes: %0d", dash_count);
        $display("Letter gaps: %0d", lg_count);
        $display("Word gaps: %0d", wg_count);

        // Verify results
        if (dot_count == 3 &&
            dash_count == 1 &&
            lg_count == 2 &&
            wg_count == 1)
        begin
            $display("PASS: Morse Decoder");
        end
        else
        begin
            $display("FAIL: Morse Decoder");
        end

        $finish;
    end

endmodule