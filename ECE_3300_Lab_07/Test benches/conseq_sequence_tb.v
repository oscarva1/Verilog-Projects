
`timescale 1ns / 1ps

module conseq_sequence_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg x = 0;
    wire y;

    integer errors = 0;

    // Instantiate the FSM
    conseq_sequence DUT (
        .clk(clk),
        .reset_n(reset_n),
        .x(x),
        .y(y)
    );

    // Generate 100 MHz clock
    always #5 clk = ~clk;

    // Task to apply input and check output
    task check_bit;
        input bit_value;
        input expected_y;
        begin
            @(negedge clk);
            x = bit_value;

            @(posedge clk);
            #1;

            if (y !== expected_y)
            begin
                $display("FAIL: x=%b y=%b expected=%b",
                         x, y, expected_y);
                errors = errors + 1;
            end
            else
            begin
                $display("PASS: x=%b y=%b", x, y);
            end
        end
    endtask

    initial begin

        // Reset the FSM
        #12;
        reset_n = 1;

        // Test 1: Detect 111
        check_bit(1, 0);
        check_bit(1, 0);
        check_bit(1, 1);

        // Test 2: Overlapping 11111
        check_bit(1, 1);
        check_bit(1, 1);

        // Test 3: Detect 000
        check_bit(0, 0);
        check_bit(0, 0);
        check_bit(0, 1);

        // Test 4: Overlapping 00000
        check_bit(0, 1);
        check_bit(0, 1);

        // Test 5: Alternating bits
        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(0, 0);

        // Test 6: Reset
        @(negedge clk);
        reset_n = 0;
        #1;

        if (y !== 0)
        begin
            $display("FAIL: Reset");
            errors = errors + 1;
        end

        @(negedge clk);
        reset_n = 1;

        // Test 7: Verify detection after reset
        check_bit(1, 0);
        check_bit(1, 0);
        check_bit(1, 1);

        // Final test results
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);

        $finish;
    end

endmodule

