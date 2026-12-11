`timescale 1ns / 1ps

module stopwatch_tb;

    reg clk;
    reg center;
    reg reset_n;
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    stopwatch_application #(
        .TICK_FINAL_VALUE(1),
        .DISPLAY_FINAL_VALUE(1)
    ) uut (
        .CLK100MHZ(clk),
        .BTNC(center),
        .CPU_RESETN(reset_n),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    always #5 clk = ~clk;

    task press_center;
        begin
            center = 1'b1;
            repeat (6) @(negedge clk);
            center = 1'b0;
            repeat (5) @(negedge clk);
        end
    endtask

    initial begin
        clk = 1'b0;
        center = 1'b0;
        reset_n = 1'b0;

        repeat (3) @(negedge clk);
        reset_n = 1'b1;

        if (uut.running !== 1'b0 || uut.minutes_ones !== 4'd0 ||
            uut.seconds_ones !== 4'd0 || uut.hundredths_ones !== 4'd0)
            $fatal(1, "reset state is incorrect");

        press_center();
        if (uut.running !== 1'b1)
            $fatal(1, "BTNC did not start the stopwatch");

        
        repeat (10) @(negedge uut.hundredth_tick);
        #1;
        if (uut.hundredths_tens !== 4'd1 || uut.hundredths_ones !== 4'd0 ||
            uut.seconds_ones !== 4'd0)
            $fatal(1, "hundredths count is incorrect");

        press_center();
        if (uut.running !== 1'b0)
            $fatal(1, "BTNC did not pause the stopwatch");

        repeat (20) @(posedge clk);
        if (uut.hundredths_tens !== 4'd1 || uut.hundredths_ones !== 4'd0)
            $fatal(1, "stopwatch changed while paused");

        press_center();
        if (uut.running !== 1'b1)
            $fatal(1, "BTNC did not continue the stopwatch");

        repeat (90) @(negedge uut.hundredth_tick);
        #1;
        if (uut.seconds_ones !== 4'd1 || uut.seconds_tens !== 3'd0 ||
            uut.hundredths_tens !== 4'd0 || uut.hundredths_ones !== 4'd0)
            $fatal(1, "seconds carry is incorrect");

        reset_n = 1'b0;
        #1;
        if (uut.running !== 1'b0 || uut.minutes_ones !== 4'd0 ||
            uut.seconds_ones !== 4'd0 || uut.hundredths_ones !== 4'd0)
            $fatal(1, "CPU reset did not clear the stopwatch");

        $display("stopwatch_tb PASS: start, pause, continue, carry, and reset");
        $finish;
    end

endmodule
