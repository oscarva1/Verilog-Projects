`timescale 1ns / 1ps

// Up/down/load counter used by the Lab 5 applications.
module udl_counter #(
    parameter integer BITS = 4
) (
    input                   clk,
    input                   reset_n,
    input                   enable,
    input                   up,
    input                   load,
    input  [BITS-1:0]       D,
    output [BITS-1:0]       Q
);

    reg [BITS-1:0] Q_reg;
    reg [BITS-1:0] Q_next;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            Q_reg <= {BITS{1'b0}};
        else if (enable)
            Q_reg <= Q_next;
    end

    // Loading has priority over counting.  Since Q is an unsigned vector,
    // normal Verilog overflow gives the desired modulo-2^BITS wraparound.
    always @(*) begin
        if (load)
            Q_next = D;
        else if (up)
            Q_next = Q_reg + 1'b1;
        else
            Q_next = Q_reg - 1'b1;
    end

    assign Q = Q_reg;

endmodule
