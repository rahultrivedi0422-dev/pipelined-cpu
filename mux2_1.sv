`timescale 1ps/1ps

module mux2_1 (y, a, b, sel); 

	output logic y; 
	input logic a, b, sel; 
	
	logic not_sel, w0, w1; 
	
	not #50 (not_sel, sel); 
	
	and #50 (w0, a, not_sel);
	and #50 (w1, b, sel); 
	
	or #50 (y, w0, w1); 
	
endmodule
	