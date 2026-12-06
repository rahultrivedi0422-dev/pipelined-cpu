`timescale 1ps/1ps

module ALU (A, B, ALUControl, Result, Zero, Negative, Overflow, Carryout); 

	input logic [63:0] A, B;
	input logic [2:0] ALUControl; 
	output logic [63:0] Result; 
	output logic Zero, Negative, Overflow, Carryout;

	
	logic [63:0] AndResult, OrResult, XorResult, AdderResult;
	logic [63:0] out1, out2, out3, out4, out5;
	
	logic flag; 
	
	genvar i; 
	generate 
	
		for (i = 0; i < 64; i++) begin: GateOp
	
			and #50 (AndResult[i], A[i], B[i]); 
			or #50 (OrResult[i] , A[i], B[i]); 
			xor #50 (XorResult[i], A[i], B[i]); 
		end
	endgenerate
	
	Adder64Bit A2 (.A(A), .B(B), .Cout(flag), .Sum(AdderResult), .Sel(ALUControl[0]), .Overflow(Overflow)); 
	
	genvar j;
	generate
	
		for(j = 0; j < 64; j++) begin: outputfinal
		
		//Stage 1	
			mux2_1 m0 (out1[j], B[j], 1'b0, ALUControl[0]);
			
			mux2_1 m2 (out2[j], AndResult[j], OrResult[j], ALUControl[0]);
			
			mux2_1 m3 (out3[j], XorResult[j], 1'b0, ALUControl[0]);
		
		//Stage 2
		
			mux2_1 m4 (out4[j], out1[j], AdderResult[j], ALUControl[1]);
			
			mux2_1 m5 (out5[j], out2[j], out3[j], ALUControl[1]);
			
			//Stage 3
			
			mux2_1 m6 (Result[j], out4[j], out5[j], ALUControl[2]);
				
		end 
		
	endgenerate 
	
	
	//Flags
	
	//Negative flag
	assign Negative = Result[63];
	
	//Carryout flag
	assign Carryout = flag; 
	
	//Calculation for Zero Flag
	logic [15:0] temp1;
	logic [3:0] temp2;
	
	genvar k;
	generate 
	
		//Stage 1 64 bits to 16 bits 
	
		for(k = 0; k < 16; k++) begin: zeroStage1
			or #50 (temp1[k], Result[4*k], Result[4*k+1], Result[4*k+2],
                Result[4*k+3]);
		end
		
		// Stage 2: 16 bits -> 4 bits
		for (k = 0; k < 4; k++) begin : ZeroStage2

        or #50 (temp2[k], temp1[4*k], temp1[4*k+1], temp1[4*k+2], temp1[4*k+3]);

		end
	endgenerate
	
	
	nor #50 (Zero, temp2[0], temp2[1],temp2[2], temp2[3]);
		
	
	
endmodule 
