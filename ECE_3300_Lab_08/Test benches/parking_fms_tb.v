
`timescale 1ns / 1ps

module parking_fsm_tb;

    reg clk;
    reg reset_n;
    reg a, b;

    wire car_enter;
    wire car_exit;

    integer errors;

    parking_fsm DUT (
        .clk(clk),
        .reset_n(reset_n),
        .a(a),
        .b(b),
        .car_enter(car_enter),
        .car_exit(car_exit)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Apply sensor inputs and verify outputs
    task check_step;
        input [1:0] sensor_value;
        input expected_enter;
        input expected_exit;
        begin
            @(negedge clk);
            {a, b} = sensor_value;

            @(posedge clk);
            #1;

            if (car_enter !== expected_enter ||
                car_exit !== expected_exit) begin

                $display("FAIL: sensors=%b enter=%b exit=%b",
                         sensor_value, car_enter, car_exit);
                errors = errors + 1;
            end
            else begin
                $display("PASS: sensors=%b enter=%b exit=%b",
                         sensor_value, car_enter, car_exit);
            end
        end
    endtask

    initial begin
        reset_n = 0;
        a = 0;
        b = 0;
        errors = 0;

        repeat (3) @(negedge clk);
        reset_n = 1;

        // TEST 1: One car enters
        $display("TEST 1: CAR ENTERING");

        check_step(2'b00, 0, 0);
        check_step(2'b10, 0, 0);
        check_step(2'b11, 0, 0);
        check_step(2'b01, 0, 0);
        check_step(2'b00, 1, 0);
        check_step(2'b00, 0, 0);

        // TEST 2: One car exits
        $display("TEST 2: CAR EXITING");

        check_step(2'b01, 0, 0);
        check_step(2'b11, 0, 0);
        check_step(2'b10, 0, 0);
        check_step(2'b00, 0, 1);
        check_step(2'b00, 0, 0);

        // TEST 3: Incomplete entry
        $display("TEST 3: INCOMPLETE ENTRY");

        check_step(2'b10, 0, 0);
        check_step(2'b00, 0, 0);

        // TEST 4: Incomplete exit
        $display("TEST 4: INCOMPLETE EXIT");

        check_step(2'b01, 0, 0);
        check_step(2'b00, 0, 0);

        // TEST 5: Second valid entry
        $display("TEST 5: SECOND ENTRY");

        check_step(2'b10, 0, 0);
        check_step(2'b11, 0, 0);
        check_step(2'b01, 0, 0);
        check_step(2'b00, 1, 0);
        check_step(2'b00, 0, 0);

        if (errors == 0)
            $display("ALL FSM TESTS PASSED");
        else
            $display("FSM TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule
