`timescale 1ps/1ps

module OneBitAdder (A, B, Cin, Sum, Cout);

	input logic A, B, Cin; 
	output logic Sum, Cout; 
	
	logic temp1;
	logic temp2;
	logic temp3; 

		
	xor #50 (Sum, A, B, Cin); 				//Sum 
		
	and #50 (temp1, A, B); 					//A & B
	xor #50 (temp2, A, B);					//A xor B
	and #50 (temp3, Cin, temp2);			//Cin(A xor B)
	or #50 (Cout, temp1, temp3); 	//Cout 
	
endmodule
