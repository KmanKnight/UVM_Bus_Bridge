class ctrl_reg extends uvm_reg;

	rand uvm_reg_field Reserved;
	rand uvm_reg_field TIMEOUT_EN;
	rand uvm_reg_field TIMEOUT_VAL;
	rand uvm_reg_field ERR_INT_EN;
	rand uvm_reg_field SOFT_RST;
	rand uvm_reg_field ENABLE;
	
	`uvm_object_utils(ctrl_reg)
	
	function new(string name = "ctrl_reg");
		super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
	endfunction
	
	virutal function void build();
	
		Reserved = uvm_reg_field::type_id::create("Reserved");
		TIMEOUT_EN = uvm_reg_field::type_id::create("TIMEOUT_EN");
		TIMEOUT_VAL = uvm_reg_field::type_id::create("TIMEOUT_VAL");
		ERR_INT_EN = uvm_reg_field::type_id::create("ERR_INT_EN");
		SOFT_RST = uvm_reg_field::type_id::create("SOFT_RST");
		ENABLE = uvm_reg_field::type_id::create("ENABLE");
		
		Reserved(this, 24, 8, "RO", 0, 1'b0, 1, 1, 0);
		TIMEOUT_EN(this, 1, 7, "RW", 0, 1'b0, 1, 1, 0);
		TIMEOUT_VAL(this, 3, 4, "RW", 0, 3'b111, 1, 1, 0);
		ERR_INT_EN(this, 1, 3, "RW", 0, 1'b0, 1, 1, 0);
		Reserved(this, 1, 2, "RO", 0, 1'b0, 1, 1, 0);
		SOFT_RST(this, 1, 1, "RW", 0, 1'b0, 1, 1, 0);
		ENABLE(this, 1, 0, "RW", 0, 1'b1, 1, 1, 0);
		
	endfunction
	
endclass

class status_reg extends uvm_reg;
	
	rand uvm_reg_field Reserved;
	rand uvm_reg_field ERR_INT;
	rand uvm_reg_field TIMEOUT_ERR;
	rand uvm_reg_field PSLVERR;
	rand uvm_reg_field ADDR_ERR;
	rand uvm_reg_field BUSY;
	rand uvm_reg_field READY;
	
	`uvm_object_utils(status_reg)
	
	function new(string name = "status_reg");
		super.new(name, 32, build_coverage(UVM_NO_COVERAGE))
	endfunction
	
	virtual function void build();
		
		Reserved = uvm_reg_field::type_id::create("Reserved");
		ERR_INT = uvm_reg_field::type_id::create("ERR_INT");
		TIMEOUT_ERR = uvm_reg_field::type_id::create("TIMEOUT_ERR");
		PSLVERR = uvm_reg_field::type_id::create("PSLVERR");
		ADDR_ERR = uvm_reg_field::type_id::create("ADDR_ERR");
		BUSY = uvm_reg_field::type_id::create("BUSY");
		READY = uvm_reg_field::type_id::create("READY");
		
		Reserved(this, 24, 8, "RO", 0, 1'b0, 1, 1, 0);
		ERR_INT(this, 1, 7, "W1C", 0, 1'b0, 1, 1, 0);
		TIMEOUT_ERR(this, 1, 6, "W1C", 0, 1'b0, 1, 1, 0);
		PSLVERR(this, 1, 5, "W1C", 0, 1'b0, 1, 1, 0);
		ADDR_ERR(this, 1, 4, "W1C", 0, 1'b0, 1, 1, 0);
		Reserved(this, 2, 2, "RO", 0, 1'b0, 1, 1, 0);
		BUSY(this, 1, 1, "RO", 0, 1'b0, 1, 1, 0);
		PREADY(this, 1, 0, "RO", 0, 1'b1, 1, 1, 0);
		
	endfunction
	
endclass