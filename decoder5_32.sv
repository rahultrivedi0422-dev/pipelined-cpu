`timescale 1ps/1ps

module decoder5_32(enable, address, regWrite);

	output logic [31:0] enable;
	input logic [4:0] address; 
	input logic regWrite;
	

	 logic [4:0] n;
    logic [3:0] upper;
    logic [7:0] lower;

    // Invert address bits
    genvar i;
    generate
        for (i = 0; i < 5; i++) begin : inversion
            not #50 (n[i], address[i]);
        end
    endgenerate
	 
	 
	 // Decode the upper 2 bits
    and #50 (upper[0], n[4], n[3]);
    and #50 (upper[1], n[4], address[3]);
    and #50 (upper[2], address[4], n[3]);
    and #50 (upper[3], address[4], address[3]);
	 
	 
	 // Decode the lower 3 bits
    and #50 (lower[0], n[2], n[1], n[0]);
    and #50 (lower[1], n[2], n[1], address[0]);
    and #50 (lower[2], n[2], address[1], n[0]);
    and #50 (lower[3], n[2], address[1], address[0]);

    and #50 (lower[4], address[2], n[1], n[0]);
    and #50 (lower[5], address[2], n[1], address[0]);
    and #50 (lower[6], address[2], address[1], n[0]);
    and #50 (lower[7], address[2], address[1], address[0]);
	 
	genvar j;
	genvar k;

	generate
		 for (j = 0; j < 4; j++) begin : groups
			  for (k = 0; k < 8; k++) begin : outputs
					and #50 (enable[j*8+k], upper[j], lower[k], regWrite);
			  end
		 end
	endgenerate
endmodule 