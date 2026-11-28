/*
instantiates a two port 32x3 RAM 
Inputs are 5 bit read address(r_add), 5 bit write address (w_add), 3 bit data_in,
one bit write signal, one bit clock (clk)
Outputs a 3 bit data out (data_out)
*/
module task3(r_add, w_add, clk, data_in, data_out, write);
	input logic [4:0] r_add, w_add;
	input logic [2:0] data_in;
	input logic write, clk;
	output logic [2:0] data_out;
	
	// Instantiates the two port 32x3 RAM
	ram32x3port2 inst (.clock(clk), .data(data_in), .rdaddress(r_add), .wraddress(w_add), .wren(write), .q(data_out));
	
	
endmodule 