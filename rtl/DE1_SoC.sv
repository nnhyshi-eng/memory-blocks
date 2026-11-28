/*
Top level module
Combines all modules to create final system
*/
module DE1_SoC (CLOCK_50, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, KEY, LEDR, SW); 	
   input  logic         CLOCK_50; // 50MHz clock.	
	output logic  [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5; 		
	output logic  [9:0]  LEDR; 		
	input  logic  [3:0]  KEY; 
   input  logic  [9:0]  SW;
	
 
	logic [31:0] div_clk;
	clock_divider cdiv (.clock(CLOCK_50), .divided_clocks(div_clk));
	// picks slower clock for clk_enable
	`ifdef ALTERA_RESERVED_QIS
		assign slow_clk = div_clk[25]; // for board
	`else
		assign slow_clk = div_clk[1]; // for simulation
	`endif
	
	// task 2 stuff
	logic [2:0] q_task2; // output data for task 2
	logic [4:0] address; // address for task 2
	logic [6:0] hex4_task2, hex5_task2; // hex displays for address task 2
	assign address = ~SW[9] ? SW[8:4] : 5'b0; // if switch is toggles for task 2 then set the address to the switches else set to 0
	// instantiates task 2
	task2 tk2(.address(address), .data_in(SW[3:1]), .data_out(q_task2), .write(SW[0]& ~SW[9]), .clk(~KEY[0])); // write signal only true when toggled and write signal true
	
	seg7 s1 (.hex(address[3:0]), .leds(hex4_task2)); // bottom 4 bits for bottom hex for address
	seg7 s2 (.hex({3'b000,address[4]}), .leds(hex5_task2)); // pad top one bit with zeros for addres
	
	// task 3 stuff 
	logic stable_key; // logic for output of meta_stability key
	
	// instantiate meta stability
	meta_stability ms(.d(~KEY[3]), .clk(CLOCK_50), .q(stable_key));
	logic [4:0] w_add, r_add; // write and read address for task 3
	logic enable; // logic for output of clk_enable
	
	// instantiate clk_enable
	clk_enable ce (.clk(CLOCK_50), .slow_clk(slow_clk), .enable(enable));
	
	// instantiate add_counter
	add_counter ac (.clk(CLOCK_50), .reset(stable_key), .address(r_add), .enable(enable));
	
	logic [2:0] q_task3; // output data for task 3
	assign w_add = SW[9] ? SW[8:4] : 5'b0; // if switch is toggled for task 3 then set the address to the switches else set it to 0
	
	// instantiate task 3
	task3 tk3(.r_add(r_add), .w_add(w_add), .clk(CLOCK_50), .data_in(SW[3:1]), .data_out(q_task3), .write(SW[0] & SW[9])); // write signal only true when toggled and write signal true
	
	logic [6:0] hex4_task3, hex5_task3; // output for seg7 for write address 
	seg7 s5 (.hex(w_add[3:0]), .leds(hex4_task3)); // bottom 4 bits for bottom hex write address
	seg7 s6 (.hex({3'b000,w_add[4]}), .leds(hex5_task3)); // pad top one bit with zeros write address
	
	logic [6:0] hex2, hex3; // output for seg7 for read address
	seg7 s8 (.hex(r_add[3:0]), .leds(hex2)); // bottom 4 bits for bottom hex read address
	seg7 s9 (.hex({3'b000,r_add[4]}), .leds(hex3)); // pad top one bit with zeros for read adress
	
	logic [2:0] out; // overall output data
	assign HEX4 = SW[9] ? hex4_task3 :hex4_task2;// based on switch toggled decide between task 2 or 3 hex display 
	assign HEX5 = SW[9] ? hex5_task3 :hex5_task2;// based on switch toggled decide between task 2 or 3 hex display 
	assign HEX2 = SW[9] ? hex2: 7'b1111111;// based on switch toggled decide between task 2 or 3 hex display 
	assign HEX3 = SW[9] ? hex3: 7'b1111111;// based on switch toggled decide between task 2 or 3 hex display 
	assign out = SW[9] ? q_task3: q_task2; // based on switch toggled decide between task 2 or 3 output data 
		
	// hex display for overall output data
	seg7 s7 (.hex({1'b0, SW[3:1]}),.leds(HEX1)); // data in hex pad with one zero for hex data in
	seg7 s4 (.hex({1'b0, out}), .leds(HEX0)); // data out in hex pad with one zero for hex data out
	
endmodule 