`timescale 1ns / 1ps

module reg_file_application(

    input clk,

    // SW3-SW0: data to write
    input [3:0] data_w,

    // SW10-SW4: address selection
    input [6:0] address,

    // SW15: 0 = write address, 1 = read address
    input address_select,

    // Down pushbutton
    input BTND,

    // Seven-segment outputs
    output [6:0] sseg,
    output [7:0] AN,
    output DP

);

    // ==========================================
    // INTERNAL SIGNALS
    // ==========================================

    reg [6:0] address_r = 7'd0;

    wire [3:0] data_r;
    wire WE;
    wire write_enable;

    // ==========================================
    // PUSHBUTTON DEBOUNCE AND EDGE DETECTOR
    // ==========================================

    button BUTTON_WE (
        .clk(clk),
        .in(BTND),
        .out(WE)
    );

    // Only allow writes in WRITE mode
    assign write_enable = WE & ~address_select;

    // ==========================================
    // READ ADDRESS REGISTER
    // ==========================================

    // SW15 = 1: update read address
    // SW15 = 0: hold previous read address

    always @(posedge clk)
    begin
        if (address_select)
            address_r <= address;
    end

    // ==========================================
    // 128 x 4 REGISTER FILE
    // ==========================================

    reg_file #(
        .N(7),
        .BITS(4)
    ) REGISTER_FILE (
        .clk(clk),
        .WE(write_enable),

        // Current switch address is used for writing
        .address_w(address),

        // Stored address is used for reading
        .address_r(address_r),

        .data_w(data_w),
        .data_r(data_r)
    );

    // ==========================================
    // HEX TO SEVEN-SEGMENT DISPLAY
    // ==========================================

    hex2sseg DISPLAY (
        .hex(data_r),
        .sseg(sseg)
    );

    // Enable rightmost digit only
    assign AN = 8'b11111110;

    // Decimal point OFF
    assign DP = 1'b1;

endmodule
