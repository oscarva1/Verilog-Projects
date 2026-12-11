`timescale 1ns / 1ps

module mod_counter_parameter #(
    parameter integer FINAL_VALUE = 9,
    parameter integer BITS = (FINAL_VALUE < 1) ? 1 : $clog2(FINAL_VALUE + 1)
) (
    input             clk,
    input             reset_n,
    input             enable,
    output [BITS-1:0] Q,
    output            done
);

    reg [BITS-1:0] Q_reg;
    reg [BITS-1:0] Q_next;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            Q_reg <= {BITS{1'b0}};
        else if (enable)
            Q_reg <= Q_next;
    end

    assign done = (Q_reg == FINAL_VALUE);

    always @(*) begin
        if (done)
            Q_next = {BITS{1'b0}};
        else
            Q_next = Q_reg + 1'b1;
    end

    assign Q = Q_reg;

endmodule
