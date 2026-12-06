
`timescale 1ps/1ps

module register64_tb();

    logic [63:0] q, d;
    logic enable, reset, clk;

    parameter T = 1000;

    register64 dut (.q(q), .d(d), .enable(enable), .reset(reset), .clk(clk));

    // Clock generation
    initial begin
        clk = 0;
        forever #(T/2) clk = ~clk;
    end

    initial begin

        // Test 1: Reset
        reset = 1;
        enable = 0;
        d = 64'hFFFFFFFFFFFFFFFF;

        @(posedge clk);
        #10;

        // Test 2: Write 64-bit value
        reset = 0;
        enable = 1;
        d = 64'h123456789ABCDEF0;

        @(posedge clk);
        #10;

        // Test 3: Hold previous value
        enable = 0;
        d = 64'hFFFFFFFFFFFFFFFF;

        @(posedge clk);
        #10;

        // Test 4: Write all ones
        enable = 1;
        d = 64'hFFFFFFFFFFFFFFFF;

        @(posedge clk);
        #10;

        // Test 5: Write all zeros
        d = 64'h0000000000000000;

        @(posedge clk);
        #10;

        // Test 6: Alternating bits
        d = 64'hAAAAAAAAAAAAAAAA;

        @(posedge clk);
        #10;

        // Test 7: Hold alternating pattern
        enable = 0;
        d = 64'h5555555555555555;

        @(posedge clk);
        #10;

        $stop;

    end

endmodule
