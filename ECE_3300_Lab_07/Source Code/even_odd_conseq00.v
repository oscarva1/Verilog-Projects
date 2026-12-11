
`timescale 1ns / 1ps

module even_odd_conseq00(
    input clk,
    input x,
    output reg y
);

    reg [2:0] state = 3'd0;
    reg [2:0] next_state;

    // Even parity states
    localparam E0 = 3'd0,
               E1 = 3'd1,
               E2 = 3'd2;

    // Odd parity states
    localparam O0 = 3'd3,
               O1 = 3'd4,
               O2 = 3'd5;

    // State register
    always @(posedge clk)
        state <= next_state;

    // Next-state logic
    always @(*) begin
        next_state = E0;

        case (state)

            E0: begin
                if (x == 0)
                    next_state = E1;
                else
                    next_state = O0;
            end

            E1: begin
                if (x == 0)
                    next_state = E2;
                else
                    next_state = O0;
            end

            E2: begin
                if (x == 0)
                    next_state = E2;
                else
                    next_state = O0;
            end

            O0: begin
                if (x == 0)
                    next_state = O1;
                else
                    next_state = E0;
            end

            O1: begin
                if (x == 0)
                    next_state = O2;
                else
                    next_state = E0;
            end

            O2: begin
                if (x == 0)
                    next_state = O2;
                else
                    next_state = E0;
            end

            default:
                next_state = E0;

        endcase
    end

    // Moore output
    always @(*) begin
        y = (state == O2);
    end

endmodule
