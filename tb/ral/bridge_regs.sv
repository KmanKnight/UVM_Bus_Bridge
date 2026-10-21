class ctrl_reg extends uvm_reg;

	rand uvm_reg_field reserved_h;
	rand uvm_reg_field TIMEOUT_EN;
	rand uvm_reg_field TIMEOUT_VAL;
	rand uvm_reg_field ERR_INT_EN;
	rand uvm_reg_field reserved_b2;
	rand uvm_reg_field SOFT_RST;
	rand uvm_reg_field ENABLE;
	
	`uvm_object_utils(ctrl_reg)
	
	function new(string name = "ctrl_reg");
		super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
	endfunction
	
	virtual function void build();
	
		reserved_h = uvm_reg_field::type_id::create("reserved_h");
		TIMEOUT_EN = uvm_reg_field::type_id::create("TIMEOUT_EN");
		TIMEOUT_VAL = uvm_reg_field::type_id::create("TIMEOUT_VAL");
		ERR_INT_EN = uvm_reg_field::type_id::create("ERR_INT_EN");
		reserved_b2 = uvm_reg_field::type_id::create("reserved_b2");
		SOFT_RST = uvm_reg_field::type_id::create("SOFT_RST");
		ENABLE = uvm_reg_field::type_id::create("ENABLE");
		
		reserved_h.configure(this, 24, 8, "RO", 0, 24'b0, 1, 0, 0);
		TIMEOUT_EN.configure(this, 1, 7, "RW", 0, 1'b0, 1, 1, 0);
		TIMEOUT_VAL.configure(this, 3, 4, "RW", 0, 3'b111, 1, 1, 0);
		ERR_INT_EN.configure(this, 1, 3, "RW", 0, 1'b0, 1, 1, 0);
		reserved_b2.configure(this, 1, 2, "RO", 0, 1'b0, 1, 0, 0);
		SOFT_RST.configure(this, 1, 1, "RW", 0, 1'b0, 1, 1, 0);
		ENABLE.configure(this, 1, 0, "RW", 0, 1'b1, 1, 1, 0);
		
	endfunction
	
endclass

class status_reg extends uvm_reg;
	
	rand uvm_reg_field reserved_h;
	rand uvm_reg_field ERR_INT;
	rand uvm_reg_field TIMEOUT_ERR;
	rand uvm_reg_field PSLVERR;
	rand uvm_reg_field ADDR_ERR;
	rand uvm_reg_field reserved_mid;
	rand uvm_reg_field BUSY;
	rand uvm_reg_field READY;
	
	`uvm_object_utils(status_reg)
	
	function new(string name = "status_reg");
		super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
	endfunction
	
	virtual function void build();
		
		reserved_h = uvm_reg_field::type_id::create("reserved_h");
		ERR_INT = uvm_reg_field::type_id::create("ERR_INT");
		TIMEOUT_ERR = uvm_reg_field::type_id::create("TIMEOUT_ERR");
		PSLVERR = uvm_reg_field::type_id::create("PSLVERR");
		ADDR_ERR = uvm_reg_field::type_id::create("ADDR_ERR");
		reserved_mid = uvm_reg_field::type_id::create("reserved_mid");
		BUSY = uvm_reg_field::type_id::create("BUSY");
		READY = uvm_reg_field::type_id::create("READY");
		
		reserved_h.configure(this, 24, 8, "RO", 0, 24'b0, 1, 0, 0);
		ERR_INT.configure(this, 1, 7, "W1C", 1, 1'b0, 1, 1, 0);
		TIMEOUT_ERR.configure(this, 1, 6, "W1C", 1, 1'b0, 1, 1, 0);
		PSLVERR.configure(this, 1, 5, "W1C", 1, 1'b0, 1, 1, 0);
		ADDR_ERR.configure(this, 1, 4, "W1C", 1, 1'b0, 1, 1, 0);
		reserved_mid.configure(this, 2, 2, "RO", 0, 2'b0, 1, 0, 0);
		BUSY.configure(this, 1, 1, "RO", 1, 1'b0, 1, 0, 0);
		READY.configure(this, 1, 0, "RO", 1, 1'b1, 1, 0, 0);
		
	endfunction
	
endclass

class error_info_reg extends uvm_reg;

	rand uvm_reg_field reserved_h;
	rand uvm_reg_field BEAT;
	rand uvm_reg_field reserved_b3;
	rand uvm_reg_field DIR;
	rand uvm_reg_field  CLASS;
	
	`uvm_object_utils(error_info_reg)
	
	function new(string name = "error_info_reg");
		super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
	endfunction
	
	virtual function void build();
	
		reserved_h = uvm_reg_field::type_id::create("reserved_h");
		BEAT = uvm_reg_field::type_id::create("BEAT");
		reserved_b3 = uvm_reg_field::type_id::create("reserved_b3");
		DIR = uvm_reg_field::type_id::create("DIR");
		CLASS = uvm_reg_field::type_id::create("CLASS");
		
		reserved_h.configure(this, 24, 8, "RO", 0, 24'b0, 1, 0, 0);
		BEAT.configure(this, 4, 4, "RO", 1, 4'b0, 1, 0, 0);
		reserved_b3.configure(this, 1, 3, "RO", 0, 1'b0, 1, 0, 0);
		DIR.configure(this, 1, 2, "RO", 1, 1'b0, 1, 0, 0);
		CLASS.configure(this, 2, 0, "RO", 1, 2'b0, 1, 0, 0);
		
	endfunction

endclass

class error_addr_reg extends uvm_reg;

	rand uvm_reg_field ADDR_ERR;
	
	`uvm_object_utils(error_addr_reg)
	
	function new(string name = "error_addr_reg");
		super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
	endfunction
	
	virtual function void build();
		
		ADDR_ERR = uvm_reg_field::type_id::create("ADDR_ERR");
		
		ADDR_ERR.configure(this, 32, 0, "RO", 1, 32'h00000000, 1, 0, 0);
		
	endfunction

endclass