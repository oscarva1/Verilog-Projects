`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 04:16:36 PM
// Design Name: 
// Module Name: vending_machine_fsm
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module vending_machine_fsm(
    input clk,
    input reset_n,
    input c5,
    input c10,
    input c25,
    input item_taken,

    output reg dispense,
    output reg r5,
    output reg r10,
    output reg r20,

    output reg [5:0] total,
    output reg [5:0] change
);

    localparam IDLE         = 2'b00;
    localparam DISPENSE     = 2'b01;
    localparam WAIT_RELEASE = 2'b10;

    reg [1:0] state;
    reg [5:0] next_total;

    // Calculate the amount after a coin is inserted
    always @(*) begin
        next_total = total;

        if (state == IDLE) begin
            if (c25)
                next_total = total + 6'd25;
            else if (c10)
                next_total = total + 6'd10;
            else if (c5)
                next_total = total + 6'd5;
        end
    end

    // Sequential FSM
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state  <= IDLE;
            total  <= 6'd0;
            change <= 6'd0;
        end
        else begin
            case (state)

                IDLE: begin
                    total <= next_total;
                    change <= 6'd0;

                    if (next_total >= 6'd25) begin
                        change <= next_total - 6'd25;
                        state <= DISPENSE;
                    end
                end

                DISPENSE: begin
                    if (item_taken)
                        state <= WAIT_RELEASE;
                end

                WAIT_RELEASE: begin
                    if (!item_taken) begin
                        state  <= IDLE;
                        total  <= 6'd0;
                        change <= 6'd0;
                    end
                end

                default: begin
                    state  <= IDLE;
                    total  <= 6'd0;
                    change <= 6'd0;
                end

            endcase
        end
    end

    // FSM outputs
    always @(*) begin
        dispense = 1'b0;
        r5  = 1'b0;
        r10 = 1'b0;
        r20 = 1'b0;

        if (state == DISPENSE ||
            state == WAIT_RELEASE) begin

            dispense = 1'b1;

            case (change)
                6'd5: begin
                    r5 = 1'b1;
                end

                6'd10: begin
                    r10 = 1'b1;
                end

                6'd15: begin
                    r10 = 1'b1;
                    r5 = 1'b1;
                end

                6'd20: begin
                    r20 = 1'b1;
                end

                default: begin
                    r5 = 1'b0;
                    r10 = 1'b0;
                    r20 = 1'b0;
                end
            endcase
        end
    end

endmodule