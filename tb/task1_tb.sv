// time unit specification
`timescale 1 ps / 1 ps

/*
testbench for task 1
checks the different possible inputs for the module, write, read,
overwrite, write enable is working

*/
module task1_tb();
	logic [4:0] address;
	logic [2:0] data_in;
	logic write, clk;
	logic [2:0] data_out;
	
	// create simulation clock
	parameter CLOCK_PERIOD = 10;
	
	initial begin
		clk <= 0;
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end
	
	task1 dut1 (.*);
	
	initial begin
		address <= 5'd0; write <= 1'b0; data_in <= 3'b000; @(posedge clk); // set everything to zero
		address <= 5'd0;  write <= 1'b0; data_in <= 3'b001; @(posedge clk); // make sure doesn't write anything if write signal false 
		address <= 5'd15; write <= 1'b0; data_in <= 3'b010; @(posedge clk); 
		
		address <= 5'd0;  write <= 1'b1; data_in <= 3'b001; @(posedge clk); // set address 0 to 001
		address <= 5'd15; write <= 1'b1; data_in <= 3'b010; @(posedge clk); // set address 15 to 010
		address <= 5'd31; write <= 1'b1; data_in <= 3'b111; @(posedge clk); // set address 31 to 111 -> check the max inputs for address and data_in
		
		write <= 1'b0; address <= 5'd0; @(posedge clk); // should read 001
												  @(posedge clk);
		address <= 5'd15; 				  @(posedge clk); // should read 010
												  @(posedge clk);
		address <= 5'd31; 				  @(posedge clk); // should read 111
												  @(posedge clk); // checks if write actually write the data
												  
		address <= 5'd15; write <= 1'b0; data_in <= 3'b000; @(posedge clk); // technically already checked implicitly but checks if write enable works
																			@(posedge clk); // should read 010
		
		address <= 5'd0; write <= 1'b1; data_in <= 3'b100; @(posedge clk); // make sure that you can overwrite data in address
		write <= 1'b0; address <= 5'd0; 							@(posedge clk); // should read 100 at adress 0
																			@(posedge clk);
		$stop; 
	end
	
endmodule 