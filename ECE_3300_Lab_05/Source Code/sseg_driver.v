`timescale 1ns / 1ps

module sseg_driver #(
    parameter FINAL_VALUE = 12499
)(
    input clk,
    input reset_n,

    input [5:0] I0,
    input [5:0] I1,
    input [5:0] I2,
    input [5:0] I3,
    input [5:0] I4,
    input [5:0] I5,
    input [5:0] I6,
    input [5:0] I7,

    output [6:0] sseg,
    output [7:0] AN,
    output DP
);

    wire done;
    wire [2:0] digit_select;
    reg [5:0] D_out;
    wire [0:7] decoded_digit;

    // Timer
    timer_parameter #(
        .FINAL_VALUE(FINAL_VALUE)
    ) TIMER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),
        .done(done)
    );

    // 3-bit counter
    udl_counter #(
        .BITS(3)
    ) COUNTER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(done),
        .up(1'b1),
        .load(1'b0),
        .D(3'b000),
        .Q(digit_select)
    );

    // 8-to-1 MUX
    always @(*) begin
        case (digit_select)
            3'b000: D_out = I0;
            3'b001: D_out = I1;
            3'b010: D_out = I2;
            3'b011: D_out = I3;
            3'b100: D_out = I4;
            3'b101: D_out = I5;
            3'b110: D_out = I6;
            3'b111: D_out = I7;
            default: D_out = 6'b000000;
        endcase
    end

    // 3-to-8 decoder
    decoder_generic #(
        .N(3)
    ) DECODER (
        .w(digit_select),
        .en(D_out[5]),
        .y(decoded_digit)
    );

    // Active-low digit enables
    assign AN[0] = ~decoded_digit[0];
    assign AN[1] = ~decoded_digit[1];
    assign AN[2] = ~decoded_digit[2];
    assign AN[3] = ~decoded_digit[3];
    assign AN[4] = ~decoded_digit[4];
    assign AN[5] = ~decoded_digit[5];
    assign AN[6] = ~decoded_digit[6];
    assign AN[7] = ~decoded_digit[7];

    // HEX to seven-segment
    hex2sseg HEX (
        .hex(D_out[4:1]),
        .sseg(sseg)
    );

    // Decimal point is active low
    assign DP = ~D_out[0];

endmodule