`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 02:20:58 PM
// Design Name: 
// Module Name: parking_lot_top_tb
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


module parking_lot_top_tb;

    // Inputs
    reg clk;
    reg reset_n;
    reg BTNU;
    reg BTND;

    // Outputs
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    // Test variables
    integer errors;

    // Instantiate parking lot top module
    // Reduced timer values for faster simulation
    parking_lot_top #(
        .DEBOUNCE_FINAL(3),
        .SCAN_FINAL(3)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .BTNU(BTNU),
        .BTND(BTND),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    // 100 MHz clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Apply sensor inputs and allow debounce time
    task sensors;
        input sensor_a;
        input sensor_b;
        begin
            @(negedge clk);

            BTNU = sensor_a;
            BTND = sensor_b;

            repeat (20) @(posedge clk);
        end
    endtask

    // Complete entry sequence:
    // 00 -> 10 -> 11 -> 01 -> 00
    task enter_car;
        begin
            sensors(0, 0);
            sensors(1, 0);
            sensors(1, 1);
            sensors(0, 1);
            sensors(0, 0);
        end
    endtask

    // Complete exit sequence:
    // 00 -> 01 -> 11 -> 10 -> 00
    task exit_car;
        begin
            sensors(0, 0);
            sensors(0, 1);
            sensors(1, 1);
            sensors(1, 0);
            sensors(0, 0);
        end
    endtask

    // Check occupancy count
    task check_count;
        input [15:0] expected;
        begin
            @(negedge clk);

            if (DUT.occupancy !== expected) begin
                $display("FAIL: Expected=%0d, Actual=%0d",
                         expected, DUT.occupancy);

                errors = errors + 1;
            end
            else begin
                $display("PASS: Occupancy=%0d",
                         DUT.occupancy);
            end
        end
    endtask

    // Main simulation
    initial begin

        // Initialize inputs
        reset_n = 1'b0;
        BTNU = 1'b0;
        BTND = 1'b0;
        errors = 0;

        // Apply reset
        repeat (5) @(negedge clk);
        reset_n = 1'b1;

        // TEST 1: Initial reset
        $display("TEST 1: INITIAL RESET");
        check_count(0);

        // TEST 2: One car enters
        $display("TEST 2: FIRST CAR ENTERS");
        enter_car();
        check_count(1);

        // TEST 3: Second car enters
        $display("TEST 3: SECOND CAR ENTERS");
        enter_car();
        check_count(2);

        // TEST 4: One car exits
        $display("TEST 4: FIRST CAR EXITS");
        exit_car();
        check_count(1);

        // TEST 5: Another car exits
        $display("TEST 5: SECOND CAR EXITS");
        exit_car();
        check_count(0);

        // TEST 6: Exit when parking lot is empty
        $display("TEST 6: EXIT WHEN EMPTY");
        exit_car();
        check_count(0);

        // TEST 7: Another car enters
        $display("TEST 7: THIRD CAR ENTERS");
        enter_car();
        check_count(1);

        // TEST 8: Reset while occupied
        $display("TEST 8: RESET WHILE OCCUPIED");

        @(negedge clk);
        reset_n = 1'b0;

        check_count(0);

        // Final results
        if (errors == 0)
            $display("ALL TOP LEVEL TESTS PASSED");
        else
            $display("TOP LEVEL TEST FAILED: %0d errors",
                     errors);

        $finish;

    end

endmodule