`timescale 1ns / 1ps

module counter_application(
    input clk,
    input reset_n,

    input BTNU,
    input BTND,
    input BTNC,

    input [7:0] SW,

    output [6:0] sseg,
    output [7:0] AN,
    output DP
);

    // Button pulse signals
    wire up_pulse;
    wire down_pulse;
    wire load_pulse;

    // Counter signals
    wire [7:0] count;
    wire counter_enable;
    wire counter_up;

    // Decimal digits
    wire [11:0] bcd_result;

    // Button debouncing / pulse generation
    button UP_BUTTON (
        .clk(clk),
        .in(BTNU),
        .out(up_pulse)
    );

    button DOWN_BUTTON (
        .clk(clk),
        .in(BTND),
        .out(down_pulse)
    );

    button LOAD_BUTTON (
        .clk(clk),
        .in(BTNC),
        .out(load_pulse)
    );

    // Enable counter when a button is pressed
    assign counter_enable =
        up_pulse | down_pulse | load_pulse;

    // Count up when UP is pressed
    assign counter_up = up_pulse;

    // 8-bit up/down/load counter
    udl_counter #(
        .BITS(8)
    ) COUNTER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(counter_enable),
        .up(counter_up),
        .load(load_pulse),
        .D(SW),
        .Q(count)
    );

    // Convert binary counter to BCD
    bin2bcd BCD_CONVERTER (
        .bin(count),
        .bcd(bcd_result)
    );

    // Complete seven-segment display driver
    sseg_driver #(
        .FINAL_VALUE(12499)
    ) DISPLAY (
        .clk(clk),
        .reset_n(reset_n),

        // Ones digit
        .I0({1'b1, bcd_result[3:0], 1'b0}),

        // Tens digit
        .I1({1'b1, bcd_result[7:4], 1'b0}),

        // Hundreds digit
        .I2({1'b1, bcd_result[11:8], 1'b0}),

        // Remaining digits disabled
        .I3(6'b000000),
        .I4(6'b000000),
        .I5(6'b000000),
        .I6(6'b000000),
        .I7(6'b000000),

        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

endmodule