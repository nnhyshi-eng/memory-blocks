/*
Counter module for read address
counter goes up every one second is enable is true
if reset is pressed resets the counter to 0
Inputs are one bit clock(clk), one bit reset, one bit enable
Output is the read address that is used in task 3
*/
module add_counter(clk, reset, address, enable);
	input logic clk, reset, enable;
	output logic [4:0] address;
	
	always_ff @(posedge clk) begin
		if(reset) address <= 5'd0; // set back to 0 if reset 
		else if (enable) address <= address + 5'd1; // if enable is true and not reset increment by 1
	end
	
endmodule 
	