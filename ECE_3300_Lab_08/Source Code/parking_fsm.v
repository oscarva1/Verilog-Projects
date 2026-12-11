
`timescale 1ns / 1ps

module parking_fsm(
    input clk,
    input reset_n,
    input a,
    input b,
    output reg car_enter,
    output reg car_exit
);

    // State registers
    reg [2:0] state, next_state;

    // State definitions
    localparam IDLE = 3'd0,
               E1   = 3'd1,
               E2   = 3'd2,
               E3   = 3'd3,
               X1   = 3'd4,
               X2   = 3'd5,
               X3   = 3'd6;

    // Combine sensor inputs
    wire [1:0] sensors;
    assign sensors = {a, b};

    // Sequential state register
    // Generate one-clock-cycle output pulses
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
        begin
            state <= IDLE;
            car_enter <= 1'b0;
            car_exit <= 1'b0;
        end
        else
        begin
            state <= next_state;

            car_enter <=
                (state == E3 && sensors == 2'b00);

            car_exit <=
                (state == X3 && sensors == 2'b00);
        end
    end

    // Next-state logic
    always @(*)
    begin
        next_state = IDLE;

        case (state)

            // Waiting for sensor activation
            IDLE:
            begin
                case (sensors)
                    2'b10: next_state = E1;
                    2'b01: next_state = X1;
                    default: next_state = IDLE;
                endcase
            end

            // Entry: Sensor A activated
            E1:
            begin
                case (sensors)
                    2'b10: next_state = E1;
                    2'b11: next_state = E2;
                    default: next_state = IDLE;
                endcase
            end

            // Entry: Both sensors activated
            E2:
            begin
                case (sensors)
                    2'b11: next_state = E2;
                    2'b01: next_state = E3;
                    2'b10: next_state = E1;
                    default: next_state = IDLE;
                endcase
            end

            // Entry: Sensor B remains activated
            E3:
            begin
                case (sensors)
                    2'b01: next_state = E3;
                    2'b11: next_state = E2;
                    default: next_state = IDLE;
                endcase
            end

            // Exit: Sensor B activated
            X1:
            begin
                case (sensors)
                    2'b01: next_state = X1;
                    2'b11: next_state = X2;
                    default: next_state = IDLE;
                endcase
            end

            // Exit: Both sensors activated
            X2:
            begin
                case (sensors)
                    2'b11: next_state = X2;
                    2'b10: next_state = X3;
                    2'b01: next_state = X1;
                    default: next_state = IDLE;
                endcase
            end

            // Exit: Sensor A remains activated
            X3:
            begin
                case (sensors)
                    2'b10: next_state = X3;
                    2'b11: next_state = X2;
                    default: next_state = IDLE;
                endcase
            end

            default:
                next_state = IDLE;

        endcase
    end

endmodule

