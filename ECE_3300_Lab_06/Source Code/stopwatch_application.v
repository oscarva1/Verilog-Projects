`timescale 1ns / 1ps


module stopwatch_application #(
    parameter integer TICK_FINAL_VALUE = 999_999,
    parameter integer DISPLAY_FINAL_VALUE = 199_999
) (
    input        CLK100MHZ,
    input        BTNC,
    input        CPU_RESETN,
    output [6:0] sseg,
    output [7:0] AN,
    output       DP
);

    wire hundredth_tick;
    wire start_pause_pulse;
    reg  running;

    // BCD digits for hundredths, seconds, and minutes.
    wire [3:0] hundredths_ones;
    wire [3:0] hundredths_tens;
    wire [3:0] seconds_ones;
    wire [2:0] seconds_tens;
    wire [3:0] minutes_ones;
    wire [2:0] minutes_tens;

    wire hundredths_ones_done;
    wire hundredths_tens_done;
    wire seconds_ones_done;
    wire seconds_tens_done;
    wire minutes_ones_done;
    wire minutes_tens_done;

    wire hundredths_tens_enable;
    wire second_enable;
    wire seconds_tens_enable;
    wire minute_enable;
    wire minutes_tens_enable;

    wire [5:0] digit0;
    wire [5:0] digit1;
    wire [5:0] digit2;
    wire [5:0] digit3;
    wire [5:0] digit4;
    wire [5:0] digit5;

    // The timer is a clock-enable generator.  It runs only while the
    // stopwatch is running, so pausing also freezes the tick phase.
    timer_parameter #(.FINAL_VALUE(TICK_FINAL_VALUE)) hundredth_timer (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .enable(running),
        .done(hundredth_tick)
    );

    button_resettable center_button (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .in(BTNC),
        .out(start_pause_pulse)
    );

    always @(posedge CLK100MHZ or negedge CPU_RESETN) begin
        if (!CPU_RESETN)
            running <= 1'b0;
        else if (start_pause_pulse)
            running <= ~running;
    end

    // Hundredths: 00..99.
    BCD_counter hundredths_ones_counter (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .enable(running & hundredth_tick),
        .done(hundredths_ones_done),
        .Q(hundredths_ones)
    );

    assign hundredths_tens_enable = running & hundredth_tick & hundredths_ones_done;

    BCD_counter hundredths_tens_counter (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .enable(hundredths_tens_enable),
        .done(hundredths_tens_done),
        .Q(hundredths_tens)
    );

    // Seconds: 00..59.
    assign second_enable = hundredths_tens_enable & hundredths_tens_done;

    BCD_counter seconds_ones_counter (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .enable(second_enable),
        .done(seconds_ones_done),
        .Q(seconds_ones)
    );

    assign seconds_tens_enable = second_enable & seconds_ones_done;

    mod_counter_parameter #(.FINAL_VALUE(5), .BITS(3)) seconds_tens_counter (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .enable(seconds_tens_enable),
        .done(seconds_tens_done),
        .Q(seconds_tens)
    );

    // Minutes: 00..59.  The next minute after 59 wraps to 00.
    assign minute_enable = seconds_tens_enable & seconds_tens_done;

    BCD_counter minutes_ones_counter (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .enable(minute_enable),
        .done(minutes_ones_done),
        .Q(minutes_ones)
    );

    assign minutes_tens_enable = minute_enable & minutes_ones_done;

    mod_counter_parameter #(.FINAL_VALUE(5), .BITS(3)) minutes_tens_counter (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .enable(minutes_tens_enable),
        .done(minutes_tens_done),
        .Q(minutes_tens)
    );

    // i0 is the rightmost digit.  The decimal point is active-low, so the
    // points after MM and SS use dp=0.  i6 and i7 are blank.
    assign digit0 = {1'b1, hundredths_ones, 1'b1};
    assign digit1 = {1'b1, hundredths_tens, 1'b1};
    assign digit2 = {1'b1, seconds_ones, 1'b0};
    assign digit3 = {1'b1, 1'b0, seconds_tens, 1'b1};
    assign digit4 = {1'b1, minutes_ones, 1'b0};
    assign digit5 = {1'b1, 1'b0, minutes_tens, 1'b1};

    sseg_driver #(.FINAL_VALUE(DISPLAY_FINAL_VALUE)) display_driver (
        .clk(CLK100MHZ),
        .reset_n(CPU_RESETN),
        .i0(digit0),
        .i1(digit1),
        .i2(digit2),
        .i3(digit3),
        .i4(digit4),
        .i5(digit5),
        .i6(6'b0),
        .i7(6'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

endmodule
