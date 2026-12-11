
`timescale 1ns / 1ps

module dual_sequence_detector(
    input clk,
    input x,
    output reg y
);

    reg [2:0] state = 3'd0;
    reg [2:0] next_state;

    localparam S0   = 3'd0,
               S1   = 3'd1,  // 0
               S2   = 3'd2,  // 01
               S3   = 3'd3,  // 1
               S4   = 3'd4,  // 10
               S5   = 3'd5;  // 100

    // State register
    always @(posedge clk)
        state <= next_state;

    // Next-state and Mealy output logic
    always @(*) begin
        next_state = S0;
        y = 1'b0;

        case (state)
            S0: begin
                if (x == 0)
                    next_state = S1;
                else
                    next_state = S3;
            end

            S1: begin
                if (x == 0)
                    next_state = S1;
                else
                    next_state = S2;
            end

            S2: begin
                if (x == 0) begin
                    y = 1'b1;       // 010 detected
                    next_state = S4;
                end
                else
                    next_state = S3;
            end

            S3: begin
                if (x == 0)
                    next_state = S4;
                else
                    next_state = S3;
            end

            S4: begin
                if (x == 0)
                    next_state = S5;
                else
                    next_state = S2;
            end

            S5: begin
                if (x == 0)
                    next_state = S1;
                else begin
                    y = 1'b1;       // 1001 detected
                    next_state = S2;
                end
            end

            default: begin
                next_state = S0;
                y = 1'b0;
            end
        endcase
    end

endmodule
