module register64 (q, d, enable, reset, clk); 

    output logic [63:0] q;
    input logic [63:0] d;
    input logic enable, reset, clk; 

    genvar i; 

    generate
        for (i = 0; i < 64; i++) begin : reg_64

            enabled_DFF ff (.q(q[i]), .d(d[i]), .enable(enable), .reset(reset), .clk(clk));

        end
    endgenerate 

endmodule

