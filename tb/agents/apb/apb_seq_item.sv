class apb_seq_item extends uvm_sequence_item;

    logic [31:0] addr; //PADDR
	logic write; //PWRITE
	logic [31:0] wdata; //PWDATA
	logic [31:0] rdata; //PRDATA
	logic slverr; //PSLVERR
	int wait_states;
	
	// Add these signals
    logic        sel;    // PSEL
    logic        enable; // PENABLE
    logic        ready; // PREADY
	
	`uvm_object_utils_begin(apb_seq_item)
		`uvm_field_int(addr, UVM_ALL_ON)
		`uvm_field_int(write, UVM_ALL_ON)
		`uvm_field_int(wdata, UVM_ALL_ON)
		`uvm_field_int(rdata, UVM_ALL_ON)
		`uvm_field_int(slverr, UVM_ALL_ON)
		`uvm_field_int(wait_states, UVM_ALL_ON)
		
		// add to uvm_field
		`uvm_field_int(sel,    UVM_ALL_ON)
        `uvm_field_int(enable, UVM_ALL_ON)
        `uvm_field_int(ready, UVM_ALL_ON)
		
	`uvm_object_utils_end
	
	function new(string name = "apb_seq_item");
		super.new(name);
	endfunction

endclass