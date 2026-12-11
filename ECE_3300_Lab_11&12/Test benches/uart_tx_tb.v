`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:49:07 AM
// Design Name: 
// Module Name: uart_tx_tb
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


module uart_tx_tb;

    // Simulation timing
    localparam CLK_PERIOD = 10;
    localparam BIT_TIME = 16 * CLK_PERIOD;

    // Inputs
    reg clk;
    reg reset_n;
    reg tx_start;
    reg s_tick;
    reg [7:0] tx_din;

    // Outputs
    wire tx;
    wire tx_done_tick;

    // Test variables
    reg [7:0] received_data;
    integer errors;
    integer i;

    // Device Under Test
    uart_tx #(
        .DBIT(8),
        .SB_TICK(16)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .tx_start(tx_start),
        .s_tick(s_tick),
        .tx_din(tx_din),
        .tx_done_tick(tx_done_tick),
        .tx(tx)
    );

    // 100 MHz clock
    initial clk = 0;
    always #(CLK_PERIOD / 2) clk = ~clk;

    // Transmit and verify one ASCII character
    task transmit_byte;
        input [7:0] value;

        begin
            received_data = 0;

            @(negedge clk);
            tx_din = value;
            tx_start = 1;

            @(negedge clk);
            tx_start = 0;

            // Wait for start bit
            wait (tx == 1'b0);

            // Sample middle of start bit
            #(BIT_TIME / 2);

            if (tx !== 1'b0)
            begin
                errors = errors + 1;
                $display("FAIL: Invalid start bit");
            end

            // Receive 8 data bits, LSB first
            for (i = 0; i < 8; i = i + 1)
            begin
                #(BIT_TIME);
                received_data[i] = tx;
            end

            // Check stop bit
            #(BIT_TIME);

            if (tx !== 1'b1)
            begin
                errors = errors + 1;
                $display("FAIL: Invalid stop bit");
            end

            // Verify transmitted character
            if (received_data === value)
            begin
                $display(
                    "PASS: Sent=%h Received=%h ASCII=%c",
                    value,
                    received_data,
                    received_data
                );
            end

            else
            begin
                errors = errors + 1;

                $display(
                    "FAIL: Sent=%h Received=%h",
                    value,
                    received_data
                );
            end

            // Wait for transmission completion
            wait (tx_done_tick == 1'b1);

            @(negedge clk);

            repeat (5) @(negedge clk);
        end
    endtask

    // Main test stimulus
    initial
    begin
        reset_n = 0;
        tx_start = 0;
        tx_din = 0;

        // Accelerated baud-rate sampling
        s_tick = 1;

        received_data = 0;
        errors = 0;

        repeat (5) @(negedge clk);

        reset_n = 1;

        repeat (5) @(negedge clk);

        // Verify idle state
        if (tx !== 1'b1)
            errors = errors + 1;

        // Test ASCII A
        transmit_byte(8'h41);

        // Test ASCII S
        transmit_byte(8'h53);

        // Test ASCII space
        transmit_byte(8'h20);

        $display("-----------------------------");
        $display("Total errors = %0d", errors);

        if (errors == 0)
            $display("ALL UART TX TESTS PASSED");
        else
            $display("UART TX TEST FAILED");

        $finish;
    end

    // Simulation timeout
    initial
    begin
        #100000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
