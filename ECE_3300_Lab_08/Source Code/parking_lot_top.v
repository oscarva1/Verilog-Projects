
`timescale 1ns / 1ps

module parking_lot_top #(
    parameter integer DEBOUNCE_FINAL = 1999999,
    parameter integer SCAN_FINAL = 199999
)(
    input clk,
    input reset_n,
    input BTNU,
    input BTND,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
);

    wire a, b;
    wire car_enter, car_exit;
    wire [15:0] occupancy;
    wire count_enable;
    wire count_up;

    // Debounce sensor A (BTNU)
    debouncer_delayed #(
        .DEBOUNCE_FINAL(DEBOUNCE_FINAL)
    ) DEBOUNCE_A (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(BTNU),
        .debounced(a)
    );

    // Debounce sensor B (BTND)
    debouncer_delayed #(
        .DEBOUNCE_FINAL(DEBOUNCE_FINAL)
    ) DEBOUNCE_B (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(BTND),
        .debounced(b)
    );

    // Entry and exit detector
    parking_fsm FSM0 (
        .clk(clk),
        .reset_n(reset_n),
        .a(a),
        .b(b),
        .car_enter(car_enter),
        .car_exit(car_exit)
    );

    // Do not decrement below zero
    // Do not increment beyond FFFF
    assign count_enable =
        (car_enter && occupancy != 16'hFFFF) ||
        (car_exit && occupancy != 16'h0000);

    assign count_up = car_enter;

    // Single up/down occupancy counter
    udl_counter #(
        .BITS(16)
    ) COUNTER0 (
        .clk(clk),
        .reset_n(reset_n),
        .enable(count_enable),
        .up(count_up),
        .load(1'b0),
        .D(16'd0),
        .Q(occupancy)
    );

    // Seven-segment display
    sseg_driver #(
        .FINAL_VALUE(SCAN_FINAL)
    ) DISPLAY0 (
        .clk(clk),
        .reset_n(reset_n),

        .i0({1'b1, occupancy[3:0],   1'b1}),
        .i1({1'b1, occupancy[7:4],   1'b1}),
        .i2({1'b1, occupancy[11:8],  1'b1}),
        .i3({1'b1, occupancy[15:12], 1'b1}),

        .i4(6'b000001),
        .i5(6'b000001),
        .i6(6'b000001),
        .i7(6'b000001),

        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

endmodule
