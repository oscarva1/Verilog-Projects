`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:26:25 AM
// Design Name: 
// Module Name: uart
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


module uart #(
    parameter DBIT = 8,
    parameter SB_TICK = 16
)(
    input clk,
    input reset_n,

    // Receiver interface
    output [DBIT-1:0] r_data,
    input rd_uart,
    output rx_empty,
    input rx,

    // Transmitter interface
    input [DBIT-1:0] w_data,
    input wr_uart,
    output tx_full,
    output tx,

    // Baud-rate configuration
    input [10:0] TIMER_FINAL_VALUE
);

    // Internal signals
    wire s_tick;

    wire rx_done_tick;
    wire tx_done_tick;

    wire tx_fifo_empty;
    wire tx_start;

    wire [DBIT-1:0] rx_dout;
    wire [DBIT-1:0] tx_din;

    // Start transmission when TX FIFO is not empty
    assign tx_start = ~tx_fifo_empty;

    // Baud-rate generator
    timer_input #(
        .BITS(11)
    ) baud_rate_generator (
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),
        .FINAL_VALUE(TIMER_FINAL_VALUE),
        .done(s_tick)
    );

    // UART receiver
    uart_rx #(
        .DBIT(DBIT),
        .SB_TICK(SB_TICK)
    ) UART_RX0 (
        .clk(clk),
        .reset_n(reset_n),
        .rx(rx),
        .s_tick(s_tick),
        .rx_done_tick(rx_done_tick),
        .rx_dout(rx_dout)
    );

    // Receiver FIFO
    fifo_generator_0 rx_FIFO (
        .clk(clk),
        .srst(~reset_n),
        .din(rx_dout),
        .wr_en(rx_done_tick),
        .rd_en(rd_uart),
        .dout(r_data),
        .full(),
        .empty(rx_empty)
    );

    // UART transmitter
    uart_tx #(
        .DBIT(DBIT),
        .SB_TICK(SB_TICK)
    ) UART_TX0 (
        .clk(clk),
        .reset_n(reset_n),
        .tx_start(tx_start),
        .s_tick(s_tick),
        .tx_din(tx_din),
        .tx_done_tick(tx_done_tick),
        .tx(tx)
    );

    // Transmitter FIFO
    fifo_generator_0 tx_FIFO (
        .clk(clk),
        .srst(~reset_n),
        .din(w_data),
        .wr_en(wr_uart),
        .rd_en(tx_done_tick),
        .dout(tx_din),
        .full(tx_full),
        .empty(tx_fifo_empty)
    );

endmodule