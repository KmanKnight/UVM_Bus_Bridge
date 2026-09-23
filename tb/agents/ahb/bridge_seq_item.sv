class bridge_seq_item extends uvm_sequence_item;

	rand bit [31:0] addr; 		// HADDR
	rand bit 		write;		// HWRITE
	rand bit [2:0]	size, burst;// HSIZE, HBURST
	rand bit [31:0]	wdata;		// HWDATA
		 bit [31:0] rdata;		// HRDATA
		 bit 		resp;		// HRESP
	
	`uvm_object_utils_begin(bridge_seq_item) // Factory
		`uvm_field_int(addr, 	UVM_ALL_ON)
		`uvm_field_int(write,	UVM_ALL_ON)
		`uvm_field_int(size, 	UVM_ALL_ON)
		`uvm_field_int(burst, 	UVM_ALL_ON)
		`uvm_field_int(wdata, 	UVM_ALL_ON)
		`uvm_field_int(rdata, 	UVM_ALL_ON)
		`uvm_field_int(resp,  	UVM_ALL_ON)
	`uvm_object_utils_end
	
	function new(string name = "bridge_seq_item");
		super.new(name)
	endfunction
	
	constraint c_align { addr[1:0] == 0; } // Forces address to be multiples of 4
	
endclass