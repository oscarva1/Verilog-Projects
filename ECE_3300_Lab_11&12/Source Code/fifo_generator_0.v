`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:25:07 AM
// Design Name: 
// Module Name: fifo_generator_0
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


module fifo_generator_0 (
    input clk,
    input srst,

    input [7:0] din,
    input wr_en,
    input rd_en,

    output [7:0] dout,
    output full,
    output empty
);

    // FIFO memory: 16 locations, 8 bits each
    reg [7:0] memory [0:15];

    // Read and write pointers
    reg [3:0] wr_ptr;
    reg [3:0] rd_ptr;

    // Number of stored elements
    reg [4:0] count;

    // Internal control signals
    wire write_valid;
    wire read_valid;

    // FIFO status flags
    assign full  = (count == 5'd16);
    assign empty = (count == 5'd0);

    // Prevent overflow and underflow
    assign write_valid = wr_en & ~full;
    assign read_valid  = rd_en & ~empty;

    // First-Word Fall-Through output
    assign dout = empty ? 8'h00 : memory[rd_ptr];

    // Sequential FIFO operation
    always @(posedge clk)
    begin
        if (srst)
        begin
            wr_ptr <= 4'd0;
            rd_ptr <= 4'd0;
            count  <= 5'd0;
        end

        else
        begin

            // Write operation
            if (write_valid)
            begin
                memory[wr_ptr] <= din;
                wr_ptr <= wr_ptr + 1'b1;
            end

            // Read operation
            if (read_valid)
            begin
                rd_ptr <= rd_ptr + 1'b1;
            end

            // Update FIFO element count
            case ({write_valid, read_valid})

                // Write only
                2'b10:
                    count <= count + 1'b1;

                // Read only
                2'b01:
                    count <= count - 1'b1;

                // Simultaneous read/write or no operation
                default:
                    count <= count;

            endcase

        end
    end

endmodule