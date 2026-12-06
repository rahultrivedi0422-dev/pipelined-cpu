
`timescale 1ps/1ps

module mux64_32_1_tb();

    logic [63:0] in [0:31];
    logic [4:0] sel;
    logic [63:0] y;

    integer i;

    mux64_32_1 dut (.y(y), .in(in), .sel(sel));

    initial begin

        // Initialize all 32 registers with different values
        for (i = 0; i < 32; i = i + 1) begin
            in[i] = i + 100;
        end

        // Test 1: Select Register 0
        sel = 5'd0;
        #1000;
        $display("Test 1: sel=%d, y=%d, expected=100", sel, y);

        // Test 2: Select Register 5
        sel = 5'd5;
        #1000;
        $display("Test 2: sel=%d, y=%d, expected=105", sel, y);

        // Test 3: Select Register 15
        sel = 5'd15;
        #1000;
        $display("Test 3: sel=%d, y=%d, expected=115", sel, y);

        // Test 4: Select Register 22
        sel = 5'd22;
        #1000;
        $display("Test 4: sel=%d, y=%d, expected=122", sel, y);

        // Test 5: Select Register 31
        sel = 5'd31;
        #1000;
        $display("Test 5: sel=%d, y=%d, expected=131", sel, y);

        // Test 6: Check full 64-bit data
        in[10] = 64'hABCDEF1234567890;
        sel = 5'd10;
        #1000;
        $display("Test 6: sel=%d, y=%h, expected=ABCDEF1234567890", sel, y);

        $stop;

    end

endmodule
