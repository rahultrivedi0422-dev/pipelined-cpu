
`timescale 1ps/1ps

module mux2_1_tb();

    logic a, b, sel;
    logic y;

    mux2_1 dut (.y(y), .a(a), .b(b), .sel(sel));

    initial begin

        // Test 1: sel = 0, should output a = 0
        a = 0;
        b = 1;
        sel = 0;

        #200;
        $display("Test 1: a=%b, b=%b, sel=%b, y=%b", a, b, sel, y);

        // Test 2: sel = 0, should output a = 1
        a = 1;
        b = 0;
        sel = 0;

        #200;
        $display("Test 2: a=%b, b=%b, sel=%b, y=%b", a, b, sel, y);

        // Test 3: sel = 1, should output b = 0
        a = 1;
        b = 0;
        sel = 1;

        #200;
        $display("Test 3: a=%b, b=%b, sel=%b, y=%b", a, b, sel, y);

        // Test 4: sel = 1, should output b = 1
        a = 0;
        b = 1;
        sel = 1;

        #200;
        $display("Test 4: a=%b, b=%b, sel=%b, y=%b", a, b, sel, y);

        $stop;
    end

endmodule
