`include "debouncer.v"
`include "fsm.v"
module top_module(
    input clk,
    input reset,
    input btn0,
    input btn1,
    output [3:0] led  //r14, p14, n16 and m14
);

wire btn0_pulse;
wire btn1_pulse;

// Debouncer for button 0
debouncer db0(
    .clk(clk),
    .btn_in(btn0),
    .btn_pulse(btn0_pulse)
);

// Debouncer for button 1
debouncer db1(
    .clk(clk),
    .btn_in(btn1),
    .btn_pulse(btn1_pulse)
);

// Your FSM uses the clean pulses
fsm fsm(
    .clk(clk),
    .reset(reset),
    .btn_pulse0(btn0_pulse),
    .btn_pulse1(btn1_pulse),
    .led(led)
 );

endmodule
