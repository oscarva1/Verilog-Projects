`timescale 1ns / 1ps

module add_3(
    input  [3:0] A,
    output reg [3:0] S
);

    always @(*) begin
        case (A)
            4'b0000: S = 4'b0000;   // 0
            4'b0001: S = 4'b0001;   // 1
            4'b0010: S = 4'b0010;   // 2
            4'b0011: S = 4'b0011;   // 3
            4'b0100: S = 4'b0100;   // 4

            4'b0101: S = 4'b1000;   // 5 + 3 = 8
            4'b0110: S = 4'b1001;   // 6 + 3 = 9
            4'b0111: S = 4'b1010;   // 7 + 3 = 10
            4'b1000: S = 4'b1011;   // 8 + 3 = 11
            4'b1001: S = 4'b1100;   // 9 + 3 = 12

            default: S = 4'bxxxx;    // don't care
        endcase
    end

endmodule
