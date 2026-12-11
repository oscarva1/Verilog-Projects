`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:27:56 AM
// Design Name: 
// Module Name: uart_tx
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


module uart_tx #(
    parameter DBIT = 8,
    parameter SB_TICK = 16
)(
    input clk,
    input reset_n,
    input tx_start,
    input s_tick,
    input [DBIT-1:0] tx_din,

    output reg tx_done_tick,
    output tx
);

    // State definitions
    localparam idle  = 2'b00;
    localparam start = 2'b01;
    localparam data  = 2'b10;
    localparam stop  = 2'b11;

    // Counter width
    localparam N_BITS = (DBIT < 2) ?
                        1 : $clog2(DBIT);

    // State registers
    reg [1:0] state_reg, state_next;

    // Sampling tick counter
    reg [4:0] s_reg, s_next;

    // Data bit counter
    reg [N_BITS-1:0] n_reg, n_next;

    // Data shift register
    reg [DBIT-1:0] b_reg, b_next;

    // Transmitter output register
    reg tx_reg, tx_next;

    // Sequential logic
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
        begin
            state_reg <= idle;
            s_reg <= 0;
            n_reg <= 0;
            b_reg <= 0;
            tx_reg <= 1'b1;
        end

        else
        begin
            state_reg <= state_next;
            s_reg <= s_next;
            n_reg <= n_next;
            b_reg <= b_next;
            tx_reg <= tx_next;
        end
    end

    // Next state and output logic
    always @(*)
    begin
        state_next = state_reg;
        s_next = s_reg;
        n_next = n_reg;
        b_next = b_reg;
        tx_next = tx_reg;

        tx_done_tick = 1'b0;

        case (state_reg)

            // IDLE STATE
            idle:
            begin
                tx_next = 1'b1;

                if (tx_start)
                begin
                    state_next = start;
                    s_next = 0;
                    b_next = tx_din;
                end
            end

            // START BIT STATE
            start:
            begin
                tx_next = 1'b0;

                if (s_tick)
                begin
                    if (s_reg == 15)
                    begin
                        state_next = data;
                        s_next = 0;
                        n_next = 0;
                    end

                    else
                        s_next = s_reg + 1'b1;
                end
            end

            // DATA TRANSMISSION STATE
            data:
            begin
                tx_next = b_reg[0];

                if (s_tick)
                begin
                    if (s_reg == 15)
                    begin
                        s_next = 0;
                        b_next = b_reg >> 1;

                        if (n_reg == DBIT - 1)
                            state_next = stop;

                        else
                            n_next = n_reg + 1'b1;
                    end

                    else
                        s_next = s_reg + 1'b1;
                end
            end

            // STOP BIT STATE
            stop:
            begin
                tx_next = 1'b1;

                if (s_tick)
                begin
                    if (s_reg == SB_TICK - 1)
                    begin
                        state_next = idle;
                        tx_done_tick = 1'b1;
                    end

                    else
                        s_next = s_reg + 1'b1;
                end
            end

            default:
            begin
                state_next = idle;
                tx_next = 1'b1;
            end

        endcase
    end

    // Serial transmitter output
    assign tx = tx_reg;

endmodule