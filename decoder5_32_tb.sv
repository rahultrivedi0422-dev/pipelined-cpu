
`timescale 1ps/1ps

module decoder5_32_tb();

    logic [31:0] enable;
    logic [4:0] address;
    logic regWrite;

    decoder5_32 dut (.enable(enable), .address(address), .regWrite(regWrite));

    initial begin

        // Test 1: Disable all registers
        regWrite = 0;
        address = 5'd0;
        #300;

        // Test 2: Enable register 0
        regWrite = 1;
        address = 5'd0;
        #300;

        // Test 3: Enable register 1
        address = 5'd1;
        #300;

        // Test 4: Enable register 7
        address = 5'd7;
        #300;

        // Test 5: Enable register 8
        address = 5'd8;
        #300;

        // Test 6: Enable register 15
        address = 5'd15;
        #300;

        // Test 7: Enable register 16
        address = 5'd16;
        #300;

        // Test 8: Enable register 23
        address = 5'd23;
        #300;

        // Test 9: Enable register 24
        address = 5'd24;
        #300;

        // Test 10: Enable register 31
        address = 5'd31;
        #300;

        // Test 11: Disable writing at register 31
        regWrite = 0;
        #300;

        // Test 12: Change address while writing disabled
        address = 5'd12;
        #300;

        $stop;

    end

endmodule
