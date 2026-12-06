
`timescale 1ps/1ps

module mux4_1_tb();

    logic [3:0] in;
    logic [1:0] sel;
    logic y;

    mux4_1 dut (.y(y), .in(in), .sel(sel));

    initial begin

        // Test 1: Select in[0]
        in = 4'b1010;
        sel = 2'b00;

        #400;
        $display("Test 1: in=%b, sel=%b, y=%b", in, sel, y);

        // Test 2: Select in[1]
        in = 4'b1010;
        sel = 2'b01;

        #400;
        $display("Test 2: in=%b, sel=%b, y=%b", in, sel, y);

        // Test 3: Select in[2]
        in = 4'b1010;
        sel = 2'b10;

        #400;
        $display("Test 3: in=%b, sel=%b, y=%b", in, sel, y);

        // Test 4: Select in[3]
        in = 4'b1010;
        sel = 2'b11;

        #400;
        $display("Test 4: in=%b, sel=%b, y=%b", in, sel, y);

        $stop;

    end

endmodule
