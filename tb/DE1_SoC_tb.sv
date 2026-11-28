/*
testbench for top level module
verfies that initial contents of memory match ram32x3.mif file
can move between task 2 and task 3 using sw9 and independetly write data to any address
tests the hex displays to see if they are outputing the right number
*/
`timescale 1 ps / 1 ps
module DE1_SoC_tb();
	logic         CLOCK_50; // 50MHz clock.	
	logic  [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5; 		
	logic  [9:0]  LEDR; 		
	logic  [3:0]  KEY; 
   logic  [9:0]  SW;
	
	DE1_SoC dut1 (.*);
	parameter T = 20;
	
	// define simulated clock
	initial begin
		CLOCK_50 <= 0;
		forever  #(T/2)  CLOCK_50 <= ~CLOCK_50;
	end  // initial clock
	
	
	initial begin
		SW <= 10'd0; KEY <= 4'b1111; @(posedge CLOCK_50); // initialize the inputs
		SW[9] <= 0; SW[8:4] <= 5'd5; SW[3:1] <= 3'd2; SW[0] <= 1; @(posedge CLOCK_50); // data in is 2, address is 5, data out should be 2
		KEY[0] <= 0; @(posedge CLOCK_50);// save the change
		KEY[0] <= 1; @(posedge CLOCK_50);
		SW[0] <= 0; SW[8:4] <= 5'd5; @(posedge CLOCK_50); // data out should be 2
		
		SW[9] <= 1; @(posedge CLOCK_50) // task 3
		KEY[3] <= 0; @(posedge CLOCK_50); // reset
      KEY[3] <= 1; @(posedge CLOCK_50);
		
		SW[8:4] <= 5'd15; SW[3:1] = 3'b100; SW[0]   = 1; @(posedge CLOCK_50); // write address 15, write data 4
      SW[0] <= 0; repeat(60) @(posedge CLOCK_50); // want to see address 15 in data out 15*4
		
		// task 3
		SW[9] <= 1; @(posedge CLOCK_50) // task 3
		KEY[3] <= 0; @(posedge CLOCK_50); // reset
      KEY[3] <= 1; @(posedge CLOCK_50);
		SW[8:4] <= 5'd5; SW[3:1] = 3'b101; SW[0]   = 1; @(posedge CLOCK_50); // write address 5, write data 5
      SW[0] <= 0; repeat(20) @(posedge CLOCK_50); // want to see address 5 in data out 
		
		// task 2
		SW[9] <= 0; SW[8:4] <= 5'd5; @(posedge CLOCK_50); // should read 2 since it stays the same not 5
		
		SW[9] <= 0; SW[8:4] <= 5'd15; SW[3:1] <= 3'd7; SW[0] <= 1; @(posedge CLOCK_50); // data in is 7, address is 15, data out should be 7
		KEY[0] <= 0; @(posedge CLOCK_50); // save change 
		KEY[0] <= 1; @(posedge CLOCK_50);
		SW[0] <= 0; SW[8:4] <= 5'd15; @(posedge CLOCK_50); // data out should be 7 
		
		// task 3
		KEY[3] <= 0; @(posedge CLOCK_50); // reset
      KEY[3] <= 1; @(posedge CLOCK_50);
		SW[9] <= 1; SW[8:4] <= 5'd15; @(posedge CLOCK_50); // should read 4 not 7 task 3
		SW[0] <= 0; repeat(60) @(posedge CLOCK_50);
		
		SW[8:4] <= 5'd31; SW[3:1] <= 3'b111; SW[0] <= 1; @(posedge CLOCK_50); // does it show 31 correctly on display
		SW[0]   <= 0; @(posedge CLOCK_50);
		
		// try write to task 2 when in task 3
		SW[9] <= 1; SW[8:4] <= 5'd10; SW[3:1] <= 3'b111; SW[0] <= 1; @(posedge CLOCK_50); // address 10 to 7
		KEY[0] <= 0; @(posedge CLOCK_50); // try to save change
		KEY[0] <= 1; @(posedge CLOCK_50); //shouldn't write anything
		
		// back to task 2 and see it theres nothing
		SW[9] <= 0; SW[8:4] <= 5'd10; SW[0] <= 0; repeat(2)@(posedge CLOCK_50);
		
		SW[9] <= 1; repeat(190) @(posedge CLOCK_50); // to see 0- to 31 then go back to 0
		
		$stop;
	end
	
endmodule 