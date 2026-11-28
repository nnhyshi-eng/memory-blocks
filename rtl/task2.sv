/*
Creates 32x3 Ram with multidimensional array
takes in 5 bit address input, 3 bit data_in input
1 bit write enable (when true write), 1 bit clock (clk) for sync updates
and 3 bit data_out 
*/
module task2(address, data_in, data_out, write, clk);
	input logic [4:0] address;
	input logic [2:0] data_in;
	input logic write, clk;
	output logic [2:0] data_out;
	
	logic [2:0] memory_array [31:0];
	
	always_ff @(posedge clk) begin
		if(write) begin // if write signal is true output the new data written into the address
			memory_array[address] <= data_in;
			data_out <= data_in;
		end
		else
			data_out <= memory_array[address]; // else just read out the address and not write anything
	end

endmodule 