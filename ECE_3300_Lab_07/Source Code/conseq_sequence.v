
`timescale 1ns / 1ps

module conseq_sequence(
    input clk,
    input reset_n,
    input x,
    output reg y
);

    reg [2:0] state, next_state;

    // State definitions
    localparam S0 = 3'd0,  // Initial state
               S1 = 3'd1,  // One consecutive 0
               S2 = 3'd2,  // Two or more 0s
               S3 = 3'd3,  // One consecutive 1
               S4 = 3'd4;  // Two or more 1s

    // State register and registered output
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
        begin
            state <= S0;
            y <= 1'b0;
        end
        else
        begin
            state <= next_state;

            if ((state == S2 && x == 0) ||
                (state == S4 && x == 1))
                y <= 1'b1;
            else
                y <= 1'b0;
        end
    end

    // Next-state logic
    always @(*)
    begin
        case (state)

            S0:
                if (x == 0)
                    next_state = S1;
                else
                    next_state = S3;

            S1:
                if (x == 0)
                    next_state = S2;
                else
                    next_state = S3;

            S2:
                if (x == 0)
                    next_state = S2;
                else
                    next_state = S3;

            S3:
                if (x == 1)
                    next_state = S4;
                else
                    next_state = S1;

            S4:
                if (x == 1)
                    next_state = S4;
                else
                    next_state = S1;

            default:
                next_state = S0;

        endcase
    end

endmodule

