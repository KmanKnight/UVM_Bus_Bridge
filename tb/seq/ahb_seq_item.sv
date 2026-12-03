class ahb_seq_item extends uvm_sequence_item;

	rand bit [31:0] HADDR; 		// HADDR
	rand bit 		HWRITE;		// HWRITE
	rand bit [31:0]	HWDATA;		// HWDATA
	randc bit [2:0]  HBURST;
		 bit [31:0] HRDATA;		// HRDATA
		 bit [2:0]	HSIZE; // HSIZE, HBURST
		 bit 		HRESP, HRESETn;		// HRESP
		 bit [1:0]  HTRANS;
		 
		 // Add these signals
         bit        HSEL;
         bit        HREADY_IN;
         bit        HREADY_OUT;
		 
	rand bit [4:0]	rand_inc_count; //Used to create random item amounts for HB_INCR
         
         //ENUM
         bit [5:0]  CURRENT_TEST;
		 
		 bit multi_trans = 0;
		 bit is_mid_reset = 0;
		 bit is_soft_reset_mid_transfer = 0;
		 bit no_interrupt = 0;
	
	`uvm_object_utils_begin(ahb_seq_item) // Factory
		`uvm_field_int(HADDR, 	UVM_ALL_ON)
		`uvm_field_int(HWRITE,	UVM_ALL_ON)
		`uvm_field_int(HSIZE, 	UVM_ALL_ON)
		`uvm_field_int(HBURST, 	UVM_ALL_ON)
		`uvm_field_int(HWDATA, 	UVM_ALL_ON)
		`uvm_field_int(HRDATA, 	UVM_ALL_ON)
		`uvm_field_int(HRESP,  	UVM_ALL_ON)
		`uvm_field_int(HRESETn, UVM_ALL_ON)
		`uvm_field_int(HTRANS,  UVM_ALL_ON)
		
		// Add uvm field for new signals
		`uvm_field_int(HSEL,       UVM_ALL_ON)
        `uvm_field_int(HREADY_IN,  UVM_ALL_ON)
        `uvm_field_int(HREADY_OUT, UVM_ALL_ON)
		
	`uvm_object_utils_end
	
	function new(string name = "bridge_seq_item");
		super.new(name);
	endfunction
	
	constraint c_align 			{ HADDR[1:0] == 0; } // Forces address to be multiples of 4
	constraint c_hburst_valid 	{ HBURST inside {3'b001, 3'b011, 3'b101, 3'b111}; } // Forces HBURST to be one of the valid encodings
	constraint c_rand_inc_valid { rand_inc_count > 0; rand_inc_count < 21;} //Makes rand inc count more than 0.
	//constraint c_valid { HADDR < 'h800; }
	
endclass