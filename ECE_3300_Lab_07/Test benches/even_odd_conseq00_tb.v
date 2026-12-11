
`timescale 1ns / 1ps

module even_odd_conseq00_tb;

    reg clk = 0;
    reg x = 0;
    wire y;

    integer errors = 0;

    // Instantiate the FSM
    even_odd_conseq00 DUT (
        .clk(clk),
        .x(x),
        .y(y)
    );

    // Generate 100 MHz clock
    always #5 clk = ~clk;

    // Apply input and verify output
    task check_bit;
        input bit_value;
        input expected_y;
        begin
            @(negedge clk);
            x = bit_value;

            @(posedge clk);
            #1;

            if (y !== expected_y) begin
                $display("FAIL: x=%b y=%b expected=%b",
                         x, y, expected_y);
                errors = errors + 1;
            end
            else begin
                $display("PASS: x=%b y=%b",
                         x, y);
            end
        end
    endtask

    initial begin

        // Test 1: Detect 100
        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(0, 1);

        // Test 2: Additional zero
        check_bit(0, 1);

        // Test 3: Change parity
        check_bit(1, 0);

        // Test 4: Even parity with 00
        check_bit(0, 0);
        check_bit(0, 0);

        // Test 5: Odd parity with 00
        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(0, 1);

        // Test 6: Additional zero
        check_bit(0, 1);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);

        $finish;
    end

endmodule
