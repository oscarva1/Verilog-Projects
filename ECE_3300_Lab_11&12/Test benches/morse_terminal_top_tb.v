`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:54:21 AM
// Design Name: 
// Module Name: morse_terminal_top_tb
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


module morse_terminal_top_tb;

    //========================================
    // Simulation timing parameters
    //========================================

    localparam UNIT = 100;
    localparam UART_FINAL = 3;
    localparam CLK_PERIOD = 10;

    localparam BIT_TIME =
        16 * (UART_FINAL + 1) * CLK_PERIOD;

    // Inputs
    reg clk;
    reg reset_n;
    reg BTNC;

    // Outputs
    wire tx;
    wire [7:0] LED;

    // UART reception variables
    reg [7:0] received_data;
    reg [7:0] expected [0:3];

    integer received_count;
    integer errors;
    integer i;

    //========================================
    // Device Under Test
    //========================================

    morse_terminal_top #(
        .MORSE_FINAL(UNIT - 1),
        .DEBOUNCE_FINAL(3),
        .UART_FINAL(UART_FINAL)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .BTNC(BTNC),
        .tx(tx),
        .LED(LED)
    );

    //========================================
    // 100 MHz clock generation
    //========================================

    initial clk = 0;

    always #(CLK_PERIOD / 2)
        clk = ~clk;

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
    // Generate Morse timing gap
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
    // Virtual UART receiver
    //========================================

    initial
    begin
        received_data = 8'h00;

        // Wait until reset is released
        wait (reset_n == 1'b1);

        forever
        begin

            // Detect falling edge of start bit
            @(negedge tx);

            // Sample middle of start bit
            #(BIT_TIME / 2);

            if (tx === 1'b0)
            begin
                received_data = 8'h00;

                // Receive 8 data bits, LSB first
                for (i = 0; i < 8; i = i + 1)
                begin
                    #(BIT_TIME);

                    received_data[i] = tx;
                end

                // Verify stop bit
                #(BIT_TIME);

                if (tx !== 1'b1)
                begin
                    errors = errors + 1;

                    $display(
                        "FAIL: Invalid stop bit"
                    );
                end

                // Verify received ASCII character
                if (received_count < 4)
                begin
                    if (received_data ===
                        expected[received_count])
                    begin
                        $display(
                            "PASS: Received=%h ASCII=%c",
                            received_data,
                            received_data
                        );
                    end

                    else
                    begin
                        errors = errors + 1;

                        $display(
                            "FAIL: Expected=%h Received=%h",
                            expected[received_count],
                            received_data
                        );
                    end
                end

                else
                begin
                    errors = errors + 1;

                    $display(
                        "FAIL: Unexpected character"
                    );
                end

                received_count = received_count + 1;

            end

            else
            begin
                errors = errors + 1;

                $display(
                    "FAIL: Invalid start bit"
                );
            end
        end
    end

    //========================================
    // Main test stimulus
    //========================================

    initial
    begin

        // Initialize inputs
        reset_n = 1'b0;
        BTNC = 1'b0;

        received_count = 0;
        errors = 0;

        // Expected ASCII sequence: SOS + Space
        expected[0] = 8'h53; // S
        expected[1] = 8'h4F; // O
        expected[2] = 8'h53; // S
        expected[3] = 8'h20; // Space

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

        // Allow UART to finish transmitting
        repeat (3000) @(negedge clk);

        //====================================
        // Test 5: Verify received characters
        //====================================

        if (received_count != 4)
        begin
            errors = errors + 1;

            $display(
                "FAIL: Expected 4 characters, received %0d",
                received_count
            );
        end

        //====================================
        // Final simulation results
        //====================================

        $display("-----------------------------");

        $display(
            "Received count = %0d",
            received_count
        );

        $display(
            "Total errors   = %0d",
            errors
        );

        $display("-----------------------------");

        if (errors == 0)
            $display(
                "ALL MORSE TERMINAL TESTS PASSED"
            );

        else
            $display(
                "MORSE TERMINAL TEST FAILED"
            );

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
