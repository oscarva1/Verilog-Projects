
`timescale 1ns / 1ps

module dual_sequence_detector_tb;

    reg clk = 0;
    reg x = 0;
    wire y;

    integer errors = 0;

    dual_sequence_detector DUT (
        .clk(clk),
        .x(x),
        .y(y)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    task check_bit;
        input bit_value;
        input expected_y;
        begin
            @(negedge clk);
            x = bit_value;
            #1;

            if (y !== expected_y) begin
                $display("FAIL: x=%b y=%b expected=%b",
                         x, y, expected_y);
                errors = errors + 1;
            end
            else
                $display("PASS: x=%b y=%b", x, y);

            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        // Let the initial state settle
        #2;

        // Test 1: 010
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(0, 1);

        // Test 2: Overlapping 010
        check_bit(1, 0);
        check_bit(0, 1);

        // Test 3: 1001
        check_bit(0, 0);
        check_bit(1, 1);

        // Test 4: Another overlapping 010
        check_bit(0, 1);

        // Test 5: No detection
        check_bit(0, 0);
        check_bit(0, 0);

        // Test 6: More detections
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(0, 1);
        check_bit(0, 0);
        check_bit(1, 1);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);

        $finish;
    end

endmodule
