`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:30:47 AM
// Design Name: 
// Module Name: uart_rx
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


module uart_rx #(
    parameter DBIT = 8,
    parameter SB_TICK = 16
)(
    input clk,
    input reset_n,
    input rx,
    input s_tick,

    output reg rx_done_tick,
    output [DBIT-1:0] rx_dout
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

    // Received data shift register
    reg [DBIT-1:0] b_reg, b_next;

    // Sequential logic
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
        begin
            state_reg <= idle;
            s_reg <= 0;
            n_reg <= 0;
            b_reg <= 0;
        end

        else
        begin
            state_reg <= state_next;
            s_reg <= s_next;
            n_reg <= n_next;
            b_reg <= b_next;
        end
    end

    // Next state and output logic
    always @(*)
    begin
        state_next = state_reg;
        s_next = s_reg;
        n_next = n_reg;
        b_next = b_reg;

        rx_done_tick = 1'b0;

        case (state_reg)

            // IDLE STATE
            idle:
            begin
                if (!rx)
                begin
                    state_next = start;
                    s_next = 0;
                end
            end

            // START BIT STATE
            start:
            begin
                if (s_tick)
                begin
                    if (s_reg == 7)
                    begin
                        // Verify valid start bit
                        if (!rx)
                        begin
                            state_next = data;
                            s_next = 0;
                            n_next = 0;
                        end

                        else
                            state_next = idle;
                    end

                    else
                        s_next = s_reg + 1'b1;
                end
            end

            // DATA RECEPTION STATE
            data:
            begin
                if (s_tick)
                begin
                    if (s_reg == 15)
                    begin
                        s_next = 0;

                        // Receive data LSB first
                        b_next = {rx, b_reg[DBIT-1:1]};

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
                if (s_tick)
                begin
                    if (s_reg == SB_TICK - 1)
                    begin
                        state_next = idle;

                        // Verify valid stop bit
                        if (rx)
                            rx_done_tick = 1'b1;
                    end

                    else
                        s_next = s_reg + 1'b1;
                end
            end

            default:
                state_next = idle;

        endcase
    end

    // Received parallel data output
    assign rx_dout = b_reg;

endmodule
