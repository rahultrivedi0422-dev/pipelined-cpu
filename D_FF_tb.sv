
`timescale 1ps/1ps

module D_FF_tb();

    logic q;
    logic d, reset, clk;

    D_FF dut (.q(q), .d(d), .reset(reset), .clk(clk));

    parameter T = 200;

    // Generate clock
    initial begin
        clk = 0;
        forever #(T/2) clk = ~clk;
    end

    initial begin

        // Test 1: Reset flip-flop
        reset = 1;
        d = 1;

        @(posedge clk);
        #10;
        $display("Test 1: reset=%b, d=%b, q=%b, expected=0", reset, d, q);

        // Test 2: Store 1
        reset = 0;
        d = 1;

        @(posedge clk);
        #10;
        $display("Test 2: reset=%b, d=%b, q=%b, expected=1", reset, d, q);

        // Test 3: Store 0
        d = 0;

        @(posedge clk);
        #10;
        $display("Test 3: reset=%b, d=%b, q=%b, expected=0", reset, d, q);


        // Test 5: Capture new data at rising edge
        @(posedge clk);
        #10;
        $display("Test 5: After rising edge, d=%b, q=%b, expected=1",
                 d, q);

        $stop;

    end

endmodule
