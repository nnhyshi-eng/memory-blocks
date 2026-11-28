/*
testbench for add_counter
Checks if counter only increments when the enable signal is true,
and loops back to 0 when it's at the max of 31
*/
module add_counter_tb();
	logic clk, reset, enable;
	logic [4:0] address;
	add_counter(.*);
	
	// create simulation clock
	parameter CLOCK_PERIOD = 10;
	
	initial begin
		clk <= 0;
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end
	
	initial begin
		reset <= 1; enable <= 0; @(posedge clk);
      reset <= 0; repeat(5) @(posedge clk); // counter stay at 0 bc enable false
		
		enable <= 1; @(posedge clk); // count incr
      enable <= 0; repeat(3) @(posedge clk);
		
		enable <= 1; @(posedge clk); // count incr
      enable <= 0; repeat(3) @(posedge clk);
		
      enable <= 1; repeat(35) @(posedge clk); // checks if it goes back to 0 after 31
      enable <= 0; @(posedge clk); 

      $stop;
	end
	
endmodule 