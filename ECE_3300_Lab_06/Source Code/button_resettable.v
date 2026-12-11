`timescale 1ns / 1ps

module button_resettable (
    input  clk,
    input  reset_n,
    input  in,
    output out
);

    reg [2:0] Q_reg;
    reg [2:0] Q_next;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            Q_reg <= 3'b000;
        else
            Q_reg <= Q_next;
    end

    always @(*)
        Q_next = {in, Q_reg[2:1]};

    assign out = (&Q_reg[2:1]) & ~Q_reg[0];

endmodule
