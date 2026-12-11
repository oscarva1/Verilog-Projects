`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 07:59:44 AM
// Design Name: 
// Module Name: morse_terminal_top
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


module morse_terminal_top #(
    parameter MORSE_FINAL = 19_999_999,
    parameter DEBOUNCE_FINAL = 1_999_999,
    parameter UART_FINAL = 650
)(
    input clk,
    input reset_n,
    input BTNC,
    output tx,
    output [7:0] LED
);

    wire b;
    wire dot, dash, lg, wg;
    wire shift;
    wire clear_symbol;

    wire [4:0] symbol;
    wire [2:0] symbol_count;

    wire [7:0] rom_addr;
    wire [7:0] ascii_data;

    wire tx_full;
    wire wr_uart;

    reg rom_valid;
    reg wg_delayed;
    reg overflow_symbol;
    reg overflow_uart;

    // Debounced Morse input
    button #(
        .DEBOUNCE_FINAL(DEBOUNCE_FINAL)
    ) BUTTON0 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(BTNC),
        .debounced(b),
        .p_edge(),
        .n_edge(),
        ._edge()
    );

    // Morse decoder
    morse_decoder_2 #(
        .TIMER_FINAL_VALUE(MORSE_FINAL)
    ) DECODER0 (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    assign shift = (dot ^ dash);
    assign clear_symbol = lg | wg;

    // Five-bit Morse shift register
    shift_register SHIFT0 (
        .clk(clk),
        .reset_n(reset_n),
        .clear(clear_symbol),
        .shift(shift && symbol_count < 5),
        .SI(dash),
        .Q(symbol)
    );

    // Three-bit symbol counter
    udl_counter #(
        .BITS(3)
    ) COUNTER0 (
        .clk(clk),
        .reset_n(reset_n),
        .enable(clear_symbol |
                (shift && symbol_count < 5)),
        .up(1'b1),
        .load(clear_symbol),
        .D(3'b000),
        .Q(symbol_count)
    );

    // Reject Morse patterns longer than five symbols
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            overflow_symbol <= 1'b0;
        else if (clear_symbol)
            overflow_symbol <= 1'b0;
        else if (shift && symbol_count == 5)
            overflow_symbol <= 1'b1;
    end

    // ROM address multiplexer
    // E0 is reserved for ASCII space
    assign rom_addr = wg ? 8'hE0 :
                      overflow_symbol ? 8'hFF :
                      {symbol_count, symbol};

    // Synchronous ASCII lookup table
    synch_rom ROM0 (
        .clk(clk),
        .addr(rom_addr),
        .data(ascii_data)
    );

    // Delay write request to match ROM latency
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
        begin
            rom_valid <= 1'b0;
            wg_delayed <= 1'b0;
        end
        else
        begin
            rom_valid <= lg && (symbol_count != 0);
            wg_delayed <= wg;
        end
    end

    assign wr_uart =
        (rom_valid | wg_delayed) && !tx_full;

    // Detect UART buffer overflow
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
            overflow_uart <= 1'b0;
        else if ((rom_valid | wg_delayed) && tx_full)
            overflow_uart <= 1'b1;
    end

    // UART module
    uart UART0 (
        .clk(clk),
        .reset_n(reset_n),

        .r_data(),
        .rd_uart(1'b0),
        .rx_empty(),
        .rx(1'b1),

        .w_data(ascii_data),
        .wr_uart(wr_uart),
        .tx_full(tx_full),
        .tx(tx),

        .TIMER_FINAL_VALUE(UART_FINAL[10:0])
    );

    // Debug LEDs
    assign LED[0] = b;
    assign LED[1] = dot;
    assign LED[2] = dash;
    assign LED[3] = lg;
    assign LED[4] = wg;
    assign LED[5] = tx_full;
    assign LED[6] = overflow_symbol;
    assign LED[7] = overflow_uart;

endmodule