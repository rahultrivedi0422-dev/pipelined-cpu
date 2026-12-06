
`timescale 1ps/1ps

module enabled_DFF_tb();

    logic q;
    logic d, enable, reset, clk;

    parameter T = 1000;

    enabled_DFF dut (.q(q), .d(d), .enable(enable), .reset(reset), .clk(clk));

    // Generate clock
    initial begin
        clk = 0;
        forever #(T/2) clk = ~clk;
    end

    initial begin

        // Test 1: Reset flip-flop
        reset = 1;
        enable = 0;
        d = 1;

        @(posedge clk);
        #10;
        $display("Test 1: reset=%b, enable=%b, d=%b, q=%b, expected=0", reset, enable, d, q);

        // Test 2: Enable = 1, store 1
        reset = 0;
        enable = 1;
        d = 1;

        @(posedge clk);
        #10;
        $display("Test 2: enable=%b, d=%b, q=%b, expected=1",
                 enable, d, q);

        // Test 3: Enable = 0, hold 1
        enable = 0;
        d = 0;

        @(posedge clk);
        #10;
        $display("Test 3: enable=%b, d=%b, q=%b, expected=1",
                 enable, d, q);

        // Test 4: Enable = 1, store 0
        enable = 1;
        d = 0;

        @(posedge clk);
        #10;
        $display("Test 4: enable=%b, d=%b, q=%b, expected=0", enable, d, q);

        // Test 5: Enable = 0, hold 0
        enable = 0;
        d = 1;

        @(posedge clk);
        #10;
        $display("Test 5: enable=%b, d=%b, q=%b, expected=0",
                 enable, d, q);

        // Test 6: Reset while enable = 1
        reset = 1;
        enable = 1;
        d = 1;

        @(posedge clk);
        #10;
        $display("Test 6: reset=%b, enable=%b, d=%b, q=%b, expected=0",
                 reset, enable, d, q);

        $stop;

    end

endmodule
