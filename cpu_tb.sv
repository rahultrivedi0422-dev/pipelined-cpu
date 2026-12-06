`timescale 1ns/1ps

module cpu_tb();
    logic clk, reset;

    cpu dut (.clk(clk), .reset(reset));

    parameter CLOCK_PERIOD = 40;
    parameter RUN_CYCLES = 1000;

    initial begin
        clk = 0;
        forever #(CLOCK_PERIOD/2) clk = ~clk;
    end

    initial begin
        reset <= 1;
        repeat (2) @(posedge clk);
        reset <= 0;

        repeat (RUN_CYCLES) @(posedge clk);
        #1;
        $stop;
    end
endmodule
