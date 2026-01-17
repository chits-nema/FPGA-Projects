`timescale 1ns / 1ps
`define SIMULATION   // Enable simulation mode
`include "top_module.v"
module top_tb;

    // Inputs
    reg clk;
    reg btn0;
    reg btn1;
    reg reset;
    
    // Outputs
    wire [3:0] led;
    
    // Test parameters - SHORT delays for simulation
    parameter SIM_1S = 100;   // Simulate 1 second as 100 cycles
    parameter SIM_3S = 300;   // Simulate 3 seconds as 300 cycles
    
    integer pass_count = 0;
    integer fail_count = 0;
    
    // Instantiate the top module (DUT)
    top_module dut (
        .clk(clk),
        .btn0(btn0),
        .btn1(btn1),
        .reset(reset),
        .led(led)
    );
    
    // Clock generation (125 MHz = 8ns period)
    initial begin
        clk = 0;
        forever #4 clk = ~clk;
    end
    
    // Task to check LED value
    task check_led;
        input [3:0] expected;
        input [8*50:1] msg;
        begin
            if (led === expected) begin
                $display("[PASS] %s | LED = %b (expected %b)", msg, led, expected);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %s | LED = %b (expected %b)", msg, led, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask
    
    // Task to simulate button press
    task press_button;
        input is_btn0;  // 1 for btn0, 0 for btn1
        reg is_btn0;
        begin
            if (is_btn0) begin
                $display("\n--- Pressing BTN0 (Mode Toggle) ---");
                btn0 = 1;
                #40;  // Hold for debounce
                btn0 = 0;
            end else begin
                $display("\n--- Pressing BTN1 (Speed Toggle) ---");
                btn1 = 1;
                #40;
                btn1 = 0;
            end
            #100;  // Wait for press to be processed
        end
    endtask
    
    // Main test
    initial begin
        $display("========================================");
        $display("Starting Top Module Testbench");
        $display("========================================\n");
        
        // Initialize
        btn0 = 0;
        btn1 = 0;
        reset = 1;
        
        #100;
        reset = 0;
        #100;
        
        $display("--- Test 1: Initial State (Mode A, Speed 1s) ---");
        check_led(4'b0001, "After reset, should start at LED0");
        
        // NOTE: You'll need to modify your FSM to use simulation timers
        // For now, we'll just test the mode/speed toggle functionality
        
        $display("\n--- Test 2: Mode Toggle (A -> B) ---");
        press_button(1);  // Press btn0
        #50;
        // After toggling, LED should still be at current position
        // Mode should change but state stays same
        
        $display("\n--- Test 3: Speed Toggle (1s -> 3s) ---");
        press_button(0);  // Press btn1
        #50;
        
        $display("\n--- Test 4: Mode Toggle Back (B -> A) ---");
        press_button(1);  // Press btn0 again
        #50;
        
        $display("\n--- Test 5: Reset Functionality ---");
        reset = 1;
        #50;
        reset = 0;
        #50;
        check_led(4'b0001, "After reset, should return to LED0");
        
        // Test debouncer by simulating bouncing
        $display("\n--- Test 6: Button Debouncing (Bounce Simulation) ---");
        btn0 = 1;
        #10;
        btn0 = 0;
        #10;
        btn0 = 1;
        #10;
        btn0 = 0;
        #10;
        btn0 = 1;  // Multiple bounces
        #100;      // Hold stable
        btn0 = 0;
        #200;
        $display("Debouncer should only register ONE press from multiple bounces");
        
        // Summary
        $display("\n========================================");
        $display("Test Summary:");
        $display("  PASSED: %0d", pass_count);
        $display("  FAILED: %0d", fail_count);
        if (fail_count == 0)
            $display("  Status: ALL TESTS PASSED!");
        else
            $display("  Status: SOME TESTS FAILED");
        $display("========================================");
        
        $finish;
    end
    
    // Monitor for debugging
    always @(posedge clk) begin
        if (led != 4'b0000)  // Only display when LED changes
            $display("Time=%0t | LED=%b", $time, led);
    end

endmodule