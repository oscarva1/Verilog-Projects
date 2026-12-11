`timescale 1ns / 1ps

module mux_8x1_6bit (
    input  [5:0] i0,
    input  [5:0] i1,
    input  [5:0] i2,
    input  [5:0] i3,
    input  [5:0] i4,
    input  [5:0] i5,
    input  [5:0] i6,
    input  [5:0] i7,
    input  [2:0] select,
    output reg [5:0] y
);

    always @(*) begin
        case (select)
            3'd0: y = i0;
            3'd1: y = i1;
            3'd2: y = i2;
            3'd3: y = i3;
            3'd4: y = i4;
            3'd5: y = i5;
            3'd6: y = i6;
            3'd7: y = i7;
            default: y = 6'b0;
        endcase
    end

endmodule
