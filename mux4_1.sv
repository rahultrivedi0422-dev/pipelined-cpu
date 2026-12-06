module mux4_1 (y, in, sel);

	output logic y;
	input logic [3:0] in;
	input [1:0] sel;
	
	logic w0, w1;
	
	mux2_1 m0 (w0, in[0], in[1], sel[0]);
	mux2_1 m1 (w1, in[2], in[3], sel[0]);
	mux2_1 m2 (y, w0, w1, sel[1]); 
	
endmodule

