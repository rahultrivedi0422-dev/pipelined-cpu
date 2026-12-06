module regfile (
    output logic [63:0] ReadData1,
    output logic [63:0] ReadData2,
    input logic [4:0] ReadRegister1,
    input logic [4:0] ReadRegister2,
    input logic [4:0] WriteRegister,
    input logic [63:0] WriteData,
    input logic RegWrite,
    input logic clk
);

	 logic reset;
	 assign reset = 1'b0;

    // 32 registers, each containing 64 bits
    logic [63:0] registers [0:31];

    // Enable signals from decoder
    logic [31:0] register_enable;

    // 5:32 decoder
    decoder5_32 decoder (.enable(register_enable),.address(WriteRegister),.regWrite(RegWrite));

    // Create registers 0 through 30
    genvar i;

    generate
        for (i = 0; i < 31; i++) begin : reg_array

            register64 reg_instance (.q(registers[i]), .d(WriteData), .enable(register_enable[i]),
                .reset(reset), .clk(clk));

        end
    endgenerate

    // Register 31 must always read as zero
    assign registers[31] = 64'b0;

    // Read port 1
    mux64_32_1 read_mux1 (.y(ReadData1), .in(registers), .sel(ReadRegister1));

    // Read port 2
    mux64_32_1 read_mux2 (.y(ReadData2), .in(registers), .sel(ReadRegister2));

endmodule
