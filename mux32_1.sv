module mux32_1 (y, in, sel);

	output logic y;
	input logic [31:0] in;
	input logic [4:0] sel; 
	
	logic [7:0] w;
	logic [1:0] z; 
	
	//Eight 4:1 MUXES
	genvar i; 
	generate
		for (i = 0; i < 8; i++) begin : stage1
			mux4_1 m (w[i], in[4*i +: 4], sel[1:0]);
		end
	endgenerate
	
	//TWO 4:1 MUX
	mux4_1 m8 (z[0], w[3:0], sel[3:2]);
   mux4_1 m9 (z[1], w[7:4], sel[3:2]);
	
	//ONE 2:1 MUX 
	mux2_1 m10 (y, z[0], z[1], sel[4]); 

endmodule 