`timescale 1ns / 1ps

// One-hot decoder with an active-high enable.
// The output is deliberately indexed [0:7] to match the lab handout.
module decoder_generic #(
    parameter integer N = 3
) (
    input  [N-1:0]       w,
    input                en,
    output reg [0:(2**N)-1] y
);

    always @(*) begin
        y = {(2**N){1'b0}};
        if (en)
            y[w] = 1'b1;
    end

endmodule
