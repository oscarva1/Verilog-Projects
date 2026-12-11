`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:50:19 AM
// Design Name: 
// Module Name: morse_ascii_top_tb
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


module morse_ascii_top_tb;

    // Simulation timing parameters
    localparam UNIT = 100;

    // Inputs
    reg clk;
    reg reset_n;
    reg BTNC;
    reg BTNU;

    // Outputs
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;
    wire [7:0] LED;

    // Error counter
    integer errors;

    //========================================
    // Device Under Test
    //========================================

    morse_ascii_top #(
        .MORSE_FINAL(UNIT - 1),
        .DEBOUNCE_FINAL(3),
        .SCAN_FINAL(9)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .BTNC(BTNC),
        .BTNU(BTNU),
        .sseg(sseg),
        .AN(AN),
        .DP(DP),
        .LED(LED)
    );

    //========================================
    // 100 MHz clock generation
    //========================================

    initial clk = 0;
    always #5 clk = ~clk;

    //========================================
    // Generate Morse symbol
    //========================================

    task send_symbol;
        input integer units;

        begin
            @(negedge clk);
            BTNC = 1'b1;

            repeat (units * UNIT)
                @(negedge clk);

            BTNC = 1'b0;
        end
    endtask

    //========================================
    // Generate timing gap
    //========================================

    task gap;
        input integer units;

        begin
            repeat (units * UNIT)
                @(negedge clk);
        end
    endtask

    //========================================
    // Generate Morse letter S: dot-dot-dot
    //========================================

    task send_S;
        begin
            send_symbol(1);
            gap(1);

            send_symbol(1);
            gap(1);

            send_symbol(1);
        end
    endtask

    //========================================
    // Generate Morse letter O: dash-dash-dash
    //========================================

    task send_O;
        begin
            send_symbol(3);
            gap(1);

            send_symbol(3);
            gap(1);

            send_symbol(3);
        end
    endtask

    //========================================
    // Read next FIFO character
    //========================================

    task read_next;
        begin
            @(negedge clk);
            BTNU = 1'b1;

            repeat (20)
                @(negedge clk);

            BTNU = 1'b0;

            repeat (20)
                @(negedge clk);
        end
    endtask

    //========================================
    // Verify FIFO ASCII output
    //========================================

    task check_ascii;
        input [7:0] expected_data;

        begin
            @(negedge clk);

            if (DUT.fifo_empty !== 1'b0 ||
                DUT.fifo_data !== expected_data)
            begin
                errors = errors + 1;

                $display(
                    "FAIL: Expected=%h Received=%h",
                    expected_data,
                    DUT.fifo_data
                );
            end

            else
            begin
                $display(
                    "PASS: ASCII=%h Character=%c",
                    DUT.fifo_data,
                    DUT.fifo_data
                );
            end
        end
    endtask

    //========================================
    // Main test stimulus
    //========================================

    initial
    begin

        // Initialize inputs
        reset_n = 1'b0;
        BTNC = 1'b0;
        BTNU = 1'b0;
        errors = 0;

        // Reset system
        repeat (10) @(negedge clk);

        reset_n = 1'b1;

        gap(1);

        //====================================
        // Test 1: Send first letter S
        //====================================

        $display("Sending Morse letter S");

        send_S();
        gap(4);

        //====================================
        // Test 2: Send letter O
        //====================================

        $display("Sending Morse letter O");

        send_O();
        gap(4);

        //====================================
        // Test 3: Send second letter S
        //====================================

        $display("Sending Morse letter S");

        send_S();

        //====================================
        // Test 4: Generate word gap
        //====================================

        gap(8);

        //====================================
        // Test 5: Verify FIFO contents
        //====================================

        $display("Checking FIFO contents");

        // First character: S
        check_ascii(8'h53);
        read_next();

        // Second character: O
        check_ascii(8'h4F);
        read_next();

        // Third character: S
        check_ascii(8'h53);
        read_next();

        // Fourth character: Space
        check_ascii(8'h20);
        read_next();

        //====================================
        // Test 6: Verify FIFO is empty
        //====================================

        if (DUT.fifo_empty !== 1'b1)
        begin
            errors = errors + 1;
            $display("FAIL: FIFO should be empty");
        end

        else
        begin
            $display("PASS: FIFO is empty");
        end

        //====================================
        // Final simulation results
        //====================================

        $display("-----------------------------");
        $display("Total errors = %0d", errors);
        $display("-----------------------------");

        if (errors == 0)
            $display("ALL MORSE ASCII TESTS PASSED");

        else
            $display("MORSE ASCII TEST FAILED");

        $finish;
    end

    //========================================
    // Simulation timeout protection
    //========================================

    initial
    begin
        #1000000;

        $display("ERROR: Simulation timeout");

        $finish;
    end

endmodule
