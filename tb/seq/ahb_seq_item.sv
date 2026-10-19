class ahb_seq_item extends uvm_sequence_item;

	rand bit [31:0] HADDR; 		// HADDR
	rand bit 		HWRITE;		// HWRITE
	rand bit [31:0]	HWDATA;		// HWDATA
		 bit [31:0] HRDATA;		// HRDATA
		 bit [2:0]	HSIZE, HBURST;// HSIZE, HBURST
		 bit 		HRESP, HRESETn;		// HRESP
		 bit [1:0]  HTRANS;
		 
		 // Add these signals
    rand bit        HSEL;
    rand bit        HREADY_IN;
         bit        HREADY_OUT;
	
	`uvm_object_utils_begin(ahb_seq_item) // Factory
		`uvm_field_int(HADDR, 		UVM_ALL_ON)
		`uvm_field_int(HWRITE,		UVM_ALL_ON)
		`uvm_field_int(HSIZE, 		UVM_ALL_ON)
		`uvm_field_int(HBURST, 		UVM_ALL_ON)
		`uvm_field_int(HWDATA, 		UVM_ALL_ON)
		`uvm_field_int(HRDATA, 		UVM_ALL_ON)
		`uvm_field_int(HRESP,  		UVM_ALL_ON)
		`uvm_field_int(HRESETn, 	UVM_ALL_ON)
		`uvm_field_int(HTRANS,  	UVM_ALL_ON)
		`uvm_field_int(HSEL,    	UVM_ALL_ON)
		`uvm_field_int(HREADY_IN,  	UVM_ALL_ON)
		
		// Add uvm field for new signals
		`uvm_field_int(HSEL,       UVM_ALL_ON)
        `uvm_field_int(HREADY_IN,  UVM_ALL_ON)
        `uvm_field_int(HREADY_OUT, UVM_ALL_ON)
		
	`uvm_object_utils_end
	
	function new(string name = "bridge_seq_item");
		super.new(name);
	endfunction
	
	constraint c_align { HADDR[1:0] == 0; } // Forces address to be multiples of 4
	//constraint c_valid { HADDR < 'h800; }
	constraint c_active { (HSEL & HREADY_IN) dist { 1 := 95, 0 := 5}; }
	
endclass