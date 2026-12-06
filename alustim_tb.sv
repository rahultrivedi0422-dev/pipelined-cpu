// Test bench for ALU
`timescale 1ns/10ps

// Meaning of signals in and out of the ALU:

// Flags:
// negative: whether the result output is negative if interpreted as 2's comp.
// zero: whether the result output was a 64-bit zero.
// overflow: on an add or subtract, whether the computation overflowed if the inputs are interpreted as 2's comp.
// carry_out: on an add or subtract, whether the computation produced a carry-out.

// cntrl			Operation						Notes:
// 000:			result = B						value of overflow and carry_out unimportant
// 010:			result = A + B
// 011:			result = A - B
// 100:			result = bitwise A & B		value of overflow and carry_out unimportant
// 101:			result = bitwise A | B		value of overflow and carry_out unimportant
// 110:			result = bitwise A XOR B	value of overflow and carry_out unimportant

module alustim_tb();

	parameter delay = 100000;

	logic		[63:0]	A, B;
	logic		[2:0]		ALUControl;
	logic		[63:0]	Result;
	logic					Zero, Negative, Overflow, Carryout;

	parameter ALU_PASS_B=3'b000, ALU_ADD=3'b010, ALU_SUBTRACT=3'b011, ALU_AND=3'b100, ALU_OR=3'b101, ALU_XOR=3'b110;
	

	ALU dut (.*);

	// Force %t's to print in a nice format.
	initial $timeformat(-9, 2, " ns", 10);

	integer i;
	logic [64:0] test_val;
	initial begin
	
	
		//Testing ALU PASS B operation
		
		$display("%t testing PASS_B operations", $time);
		ALUControl = ALU_PASS_B;
		for (i=0; i<100; i++) begin
			A = {$urandom(), $urandom()};
			B = {$urandom(), $urandom()};
			#(delay);
			assert(Result == B && Negative == B[63] && Zero == (B == '0));
		end
		
		
		//Testing ALU ADD operation
		
		$display("%t testing ADD operations", $time);
		ALUControl = ALU_ADD;
		for (i=0; i<100; i++) begin
			A = {$urandom(), $urandom()};
			B = {$urandom(), $urandom()};
			#(delay);
			test_val = {1'b0, A} + {1'b0, B};
			assert(Result == A + B && Negative == Result[63] && Zero == (Result == '0) && Carryout == test_val[64]
						&& Overflow == ((A[63] == B[63]) && (test_val[63] != A[63])));
		end
		
		
		
		//Testing ALU SUBTRACT operation
		
		$display("%t testing SUBTRACT operations", $time);
		ALUControl = ALU_SUBTRACT;
		for (i=0; i<100; i++) begin
			A = {$urandom(), $urandom()};
			B = {$urandom(), $urandom()};
			#(delay);
			test_val = {1'b0, A} + {1'b0, ~B} + 65'd1;
			assert(Result == A - B && Negative == Result[63] && Zero == (Result == '0) && Carryout == test_val[64]
						&& Overflow == ((A[63] != B[63]) && (test_val[63] != A[63])));
		end
		
		
		
		//Testing ALU AND operation
		
		$display("%t testing AND operations", $time);
		ALUControl = ALU_AND;
		for (i=0; i<100; i++) begin
			A = {$urandom(), $urandom()};
			B = {$urandom(), $urandom()};
			#(delay);
			assert(Result == (A & B) && Negative == Result[63] && Zero == (Result == '0));
		end
		
		
		
		//Testing ALU OR operation
		
		$display("%t testing OR operations", $time);
		ALUControl = ALU_OR;
		for (i=0; i<100; i++) begin
			A = {$urandom(), $urandom()};
			B = {$urandom(), $urandom()};
			#(delay);
			assert(Result == (A | B) && Negative == Result[63] && Zero == (Result == '0));
		end
		
		
		
		//Testing ALU XOR operation
		
		$display("%t testing XOR operations", $time);
		ALUControl = ALU_XOR;
		for (i=0; i<100; i++) begin
			A = {$urandom(), $urandom()};
			B = {$urandom(), $urandom()};
			#(delay);
			assert(Result == (A ^ B) && Negative == Result[63] && Zero == (Result == '0));
		end
		
	end
endmodule
