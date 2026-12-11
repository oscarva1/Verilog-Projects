`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:45:13 AM
// Design Name: 
// Module Name: synch_rob_tb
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


module synch_rom_tb;

    // Inputs
    reg clk;
    reg [7:0] addr;

    // Output
    wire [7:0] data;

    // Error counter
    integer errors;

    // Device Under Test
    synch_rom DUT (
        .clk(clk),
        .addr(addr),
        .data(data)
    );

    // 100 MHz clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // ROM verification task
    task check_rom;
        input [7:0] test_addr;
        input [7:0] expected_data;

        begin
            @(negedge clk);
            addr = test_addr;

            @(posedge clk);
            #1;

            if (data === expected_data)
            begin
                $display(
                    "PASS: Address=%h Data=%h ASCII=%c",
                    addr, data, data
                );
            end

            else
            begin
                errors = errors + 1;

                $display(
                    "FAIL: Address=%h Expected=%h Received=%h",
                    addr, expected_data, data
                );
            end
        end
    endtask

    // Main test stimulus
    initial
    begin
        addr = 8'h00;
        errors = 0;

        // Test alphabet A-Z
        check_rom(8'h41, 8'h41); // A
        check_rom(8'h88, 8'h42); // B
        check_rom(8'h8A, 8'h43); // C
        check_rom(8'h64, 8'h44); // D
        check_rom(8'h20, 8'h45); // E
        check_rom(8'h82, 8'h46); // F
        check_rom(8'h66, 8'h47); // G
        check_rom(8'h80, 8'h48); // H
        check_rom(8'h40, 8'h49); // I
        check_rom(8'h87, 8'h4A); // J
        check_rom(8'h65, 8'h4B); // K
        check_rom(8'h84, 8'h4C); // L
        check_rom(8'h43, 8'h4D); // M
        check_rom(8'h42, 8'h4E); // N
        check_rom(8'h67, 8'h4F); // O
        check_rom(8'h86, 8'h50); // P
        check_rom(8'h8D, 8'h51); // Q
        check_rom(8'h62, 8'h52); // R
        check_rom(8'h60, 8'h53); // S
        check_rom(8'h21, 8'h54); // T
        check_rom(8'h61, 8'h55); // U
        check_rom(8'h81, 8'h56); // V
        check_rom(8'h63, 8'h57); // W
        check_rom(8'h89, 8'h58); // X
        check_rom(8'h8B, 8'h59); // Y
        check_rom(8'h8C, 8'h5A); // Z

        // Test numbers 0-9
        check_rom(8'hBF, 8'h30); // 0
        check_rom(8'hAF, 8'h31); // 1
        check_rom(8'hA7, 8'h32); // 2
        check_rom(8'hA3, 8'h33); // 3
        check_rom(8'hA1, 8'h34); // 4
        check_rom(8'hA0, 8'h35); // 5
        check_rom(8'hB0, 8'h36); // 6
        check_rom(8'hB8, 8'h37); // 7
        check_rom(8'hBC, 8'h38); // 8
        check_rom(8'hBE, 8'h39); // 9

        // Test space character
        check_rom(8'hE0, 8'h20);

        // Test invalid Morse code
        check_rom(8'hFF, 8'h3F);

        // Display final results
        $display("-----------------------------");
        $display("Total tests  = 38");
        $display("Passed tests = %0d", 38 - errors);
        $display("Total errors = %0d", errors);
        $display("-----------------------------");

        if (errors == 0)
            $display("ALL ROM TESTS PASSED");
        else
            $display("ROM TEST FAILED");

        $finish;
    end

endmodule
