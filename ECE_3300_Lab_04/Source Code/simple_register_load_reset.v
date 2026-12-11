`timescale 1ns / 1ps

module simple_register_load_reset
    #(parameter N = 4)
    (
        input clk,
        input load,
        input reset_n,

        input [N-1:0] I,

        output [N-1:0] Q
    );

    reg [N-1:0] Q_reg;


    always @(posedge clk or negedge reset_n)
    begin

        if (!reset_n)

            Q_reg <= {N{1'b0}};

        else if (load)

            Q_reg <= I;

    end


    assign Q = Q_reg;


endmodule
