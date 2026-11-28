/*
instantiates the ram32x3 module
takes in 5 bit address input, 3 bit data_in input
1 bit write enable (when true write), 1 bit clock (clk) for sync updates
and 3 bit data_out 
*/

module task1(address, data_in, data_out, write, clk);
	input logic [4:0] address;
	input logic [2:0] data_in;
	input logic write, clk;
	output logic [2:0] data_out;
	
	// instantiates the ram32x3 module
	ram32x3 ram_inst(.address(address), .clock(clk), .data(data_in), .wren(write), .q(data_out));
	
endmodule
	