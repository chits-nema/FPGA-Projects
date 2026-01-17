//logic curtesy of FPGA4student.com
//https://www.fpga4student.com/2017/04/simple-debouncing-verilog-code-for.html

module debouncer(
    input clk,
    input btn_in,
    output btn_pulse
);

    wire slow_clk_en;
    wire q1,q2,q2_bar,q0;
    clock_enable u1(clk,slow_clk_en);
    my_dff_en d0(clk,slow_clk_en,btn_in,q0);

    my_dff_en d1(clk,slow_clk_en,q0,q1);
    my_dff_en d2(clk,slow_clk_en,q1,q2);
    assign q2_bar = ~q2;
    assign btn_pulse = q1 & q2_bar;

endmodule

// Slow clock enable for debouncing button 
module clock_enable(input Clk_100M,output slow_clk_en);
    reg [26:0]counter=0;
    always @(posedge Clk_100M)
    begin
       counter <= (counter >= 1249999) ? 0 : counter + 1; 
    end
    assign slow_clk_en = (counter == 1249999) ? 1'b1 : 1'b0;
endmodule
// D-flip-flop with clock enable signal for debouncing module 
module my_dff_en(input DFF_CLOCK, clock_enable,D, output reg Q=0);
    always @ (posedge DFF_CLOCK) begin
  if(clock_enable==1) 
           Q <= D;
    end
endmodule