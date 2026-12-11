
`timescale 1ns / 1ps

module debouncer_delayed #(
    parameter integer DEBOUNCE_FINAL = 1999999
)(
    input clk,
    input reset_n,
    input noisy,
    output debounced
);

    reg sync1, sync2;

    wire timer_done;
    wire timer_reset;

    // Synchronize pushbutton input
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
        begin
            sync1 <= 1'b0;
            sync2 <= 1'b0;
        end
        else
        begin
            sync1 <= noisy;
            sync2 <= sync1;
        end
    end

    // Debouncer FSM
    debouncer_delayed_fsm FSM0 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(sync2),
        .timer_done(timer_done),
        .timer_reset(timer_reset),
        .debounced(debounced)
    );

    // Debounce timer
    timer_parameter #(
        .FINAL_VALUE(DEBOUNCE_FINAL)
    ) TIMER0 (
        .clk(clk),
        .reset_n(reset_n & ~timer_reset),
        .enable(1'b1),
        .done(timer_done)
    );

endmodule

