
`timescale 1ps/1ps

module mux32_1_tb();

    logic [31:0] in;
    logic [4:0] sel;
    logic y;

    mux32_1 dut (.y(y), .in(in), .sel(sel));

    initial begin

        // Test 1: Select in[0] = 1
        in = 32'h00000001;
        sel = 5'd0;

        #600;
        $display("Test 1: sel=%d, y=%b, expected=1", sel, y);

        // Test 2: Select in[5] = 1
        in = 32'h00000020;
        sel = 5'd5;

        #600;
        $display("Test 2: sel=%d, y=%b, expected=1", sel, y);

        // Test 3: Select in[15] = 1
        in = 32'h00008000;
        sel = 5'd15;

        #600;
        $display("Test 3: sel=%d, y=%b, expected=1", sel, y);

        // Test 4: Select in[22] = 1
        in = 32'h00400000;
        sel = 5'd22;

        #600;
        $display("Test 4: sel=%d, y=%b, expected=1", sel, y);

        // Test 5: Select in[31] = 1
        in = 32'h80000000;
        sel = 5'd31;

        #600;
        $display("Test 5: sel=%d, y=%b, expected=1", sel, y);

        // Test 6: Select a bit that is 0
        in = 32'h00000001;
        sel = 5'd5;

        #600;
        $display("Test 6: sel=%d, y=%b, expected=0", sel, y);

        $stop;

    end

endmodule
