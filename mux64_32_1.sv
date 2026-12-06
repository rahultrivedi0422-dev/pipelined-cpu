module mux64_32_1 (y, in, sel); 

	output logic [63:0] y;
	input logic [63:0] in [0:31];
	input logic [4:0] sel;
	
	genvar i;

		generate
        for (i = 0; i < 64; i++) begin : muxes
            logic [31:0] bits_in;

            genvar j;
            for (j = 0; j < 32; j++) begin : inputs
                assign bits_in[j] = in[j][i];
            end

            mux32_1 m (y[i], bits_in, sel);
        end
    endgenerate
endmodule
	