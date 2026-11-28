/*
Testbench for task 3
Tests different combinations of inputs
Tests reset, if its able to read inital values from .mif file,
changing values and reading it again, make sure changing a value doesn't
change other addresses, writing and reading at the same time at different addresses
and with the same address
*/
`timescale 1 ps / 1 ps
module task3_tb();
	logic [4:0] r_add, w_add;
	logic [2:0] data_in;
	logic write, clk, reset;
	logic [2:0] data_out;
	
	// create simulation clock
	parameter CLOCK_PERIOD = 10;
	
	initial begin
		clk <= 0;
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end
	
	task3 dut3 (.*);
	
	initial begin
		reset <= 1'b1; write <= 1'b0; data_in <= 3'd0; 
		r_add <= 5'd0; w_add <= 5'd0; @(posedge clk); // reset
		
		reset <= 1'b0; @(posedge clk);
		
		r_add <= 5'd0; repeat(2) @(posedge clk); // should output 0 
		r_add <= 5'd15; repeat(2) @(posedge clk); // should output 0 
		r_add <= 5'd20; repeat(2) @(posedge clk); // should output 6
	
		w_add <= 5'd0; data_in <= 3'b111; write <= 1'b1; @(posedge clk); // change value at 0 to 7
		write <= 1'b0; r_add <= 5'd0; @(posedge clk); // should be 7 because of the change
		
		w_add <= 5'd31; data_in <= 3'b101; write <= 1'b1;
		r_add <= 5'd0; @(posedge clk); // reading a different address than the writing address should read 7
		write <= 1'b0; repeat(2) @(posedge clk);
		
		w_add <= 5'd16; data_in <= 3'b000; write <= 1'b1; @(posedge clk); // set address at 16 to 0
		write <= 1'b0; r_add <= 5'd16; @(posedge clk); // should read 0
		
		w_add <= 5'd10; data_in <= 3'b010; write <= 1'b1; @(posedge clk); // write 2 in address 10 
		write <= 1'b0; r_add <= 5'd11; @(posedge clk); // read from address 11 should read 4
		
		w_add <= 5'd12; data_in <= 3'b100; write <= 1'b1; r_add <= 5'd12; @(posedge clk); // when we selected it we clicked don't care whether new or old is outputed
													write <= 1'b0; @(posedge clk);					 // but still check in case passes in old version? for this iteration
		$stop;
	end
	
endmodule 