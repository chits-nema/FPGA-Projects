module fsm(
    input clk,
    input reset,
    input btn_pulse0,
    input btn_pulse1,
    output reg [3:0] led
);

// Mode and speed parameters
parameter MODE_A = 1'b0;
parameter MODE_B = 1'b1;
parameter SPEED_1S = 1'b0;
parameter SPEED_3S = 1'b1;

// State parameters
parameter one = 2'b00;
parameter two = 2'b01;
parameter three = 2'b10;
parameter four = 2'b11;

reg [1:0] current_state; 
reg mode;  // 0 = mode A and 1 = Mode B
reg speed, direction; // 0=1 second, 1=3 seconds, direction 1 is going down mode a and 0 is going up

// Timer stuff
reg [27:0] timer;
wire [27:0] timer_max;
//SIMULATION MODE - use short delays
`ifdef SIMULATION
    parameter SIM_TIMER_1S = 100;
    parameter SIM_TIMER_3S = 300;
`endif

// Change timer_max assignment:
`ifdef SIMULATION
    assign timer_max = (speed == SPEED_1S) ? SIM_TIMER_1S : SIM_TIMER_3S;
`else
    assign timer_max = (speed == SPEED_1S) ? 125_000_000 : 375_000_000;
`endif
// Switching between modes
always @(posedge clk) begin
    if (reset)
        mode <= MODE_A; 
    else if (btn_pulse0)
        mode <= ~mode;  
end

// Switching speeds between 1s and 3s 
always @(posedge clk) begin
    if (reset)
        speed <= SPEED_1S;  
    else if (btn_pulse1)
        speed <= ~speed;  
end

// Timer logic
always @(posedge clk) begin
    if (reset)
        timer <= 0;
    else if (timer >= timer_max - 1)
        timer <= 0;
    else
        timer <= timer + 1;
end

// State transition logic
//https://www.fpga4student.com/2017/09/verilog-code-for-moore-fsm-sequence-detector.html
always @(posedge clk) begin
    if (reset) begin
        current_state <= one;
        direction <= 0;
    end
    else if (timer == timer_max - 1) begin  // time to move to next state
        if (mode == MODE_A) begin
            // Bouncing pattern: 0->1->2->3->2->1->0
            case (current_state)
                one: begin
                    current_state <= two;
                    direction <= 0;  // going up
                end
                two: begin
                    if (direction == 0)
                        current_state <= three;
                    else
                        current_state <= one;
                end
                three: begin
                    if (direction == 0)
                        current_state <= four;
                    else
                        current_state <= two;
                end
                four: begin
                    current_state <= three;
                    direction <= 1;  // start going down
                end
            endcase
        end
        else begin  // MODE_B
            // Wrapping pattern: 0->1->2->3->0_<1->2->3
            case (current_state)
                one: current_state <= two;
                two: current_state <= three;
                three: current_state <= four;
                four: current_state <= one;
            endcase
        end
    end
end

// Output logic (one-hot encoding)
always @(*) begin
    case (current_state)
        one: led = 4'b0001;
        two: led = 4'b0010;
        three: led = 4'b0100;
        four: led = 4'b1000;
        default: led = 4'b0000;
    endcase
end

endmodule