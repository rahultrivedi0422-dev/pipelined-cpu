module enabled_DFF (q, d, enable, reset, clk);

	output logic q; 
	input logic d, enable, reset, clk;
	
	logic q_temp; 
	
	mux2_1 m0 (.y(q_temp), .a(q), .b(d), .sel(enable)); 
	
	D_FF ff0 (.q(q), .d(q_temp), .reset(reset), .clk(clk)); 
	
endmodule

