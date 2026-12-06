`timescale 1ps/1ps

module Adder64Bit (A, B, Cout, Sum, Sel, Overflow); 
	
	input logic [63:0] A, B; 
	input logic Sel; 
	output logic Cout, Overflow; 
	output logic [63:0] Sum; 
	
	logic [64:0] Carry;
	assign Carry[0] = Sel;
	
	
	logic [63:0] B_modified;
	
	
	//Adjust B based on the select line for add or subtract
	genvar j; 
	generate
			
		for (j = 0; j < 64; j++) begin : Subtract	
				
			xor #50 (B_modified[j], B[j], Sel);
			
		end 
			
	endgenerate
		
	
	//Perform Calculation for a 64 bit number
	genvar i;
	generate
		
		for (i = 0; i < 64; i++) begin : FullAdder
			
			OneBitAdder A1 (A[i], B_modified[i], Carry[i], Sum[i], Carry[i+1]); 
			
		end 
		
	endgenerate
	
	assign Cout = Carry[64];
	
	//Overflow Calculation to be connected to ALU
	
	xor #50 (Overflow, Carry[63], Carry[64]);
	
endmodule
		
	
		
		
