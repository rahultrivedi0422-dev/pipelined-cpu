`timescale 1ns/10ps

module Adder64Bit_tb ();

    logic [63:0] A, B;
    logic Sel, clk;
    logic Cout, Overflow;
    logic [63:0] Sum;

    Adder64Bit dut (.*);

    parameter T = 20000;

    // Create Clock
    initial begin
        clk = 0;
        forever #(T/2) clk = ~clk;
    end

    // Test Cases
    initial begin

        A = 64'b0; B = 64'b0; Sel = 0; @(posedge clk);

        A = 64'b0; B = 64'b0; Sel = 1; @(posedge clk);

        A = 64'b0; B = 64'b1; Sel = 0; @(posedge clk);

        A = 64'b0; B = 64'b1; Sel = 1; @(posedge clk);

        A = 64'b1; B = 64'b0; Sel = 0; @(posedge clk);

        A = 64'b1; B = 64'b0; Sel = 1; @(posedge clk);

        A = 64'b1; B = 64'b1; Sel = 0; @(posedge clk);

        A = 64'b1; B = 64'b1; Sel = 1; @(posedge clk);

        $stop;

    end

endmodule
