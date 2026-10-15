class bridge_reg_block extends uvm_reg_block;

	rand ctrl_reg CTRL;
	rand status_reg STATUS;
	rand error_info_reg ERROR_INFO;
	rand error_addr_reg ERROR_ADDR;

	`uvm_object_utils(bridge_reg_block)
	
	function new(string name = "bridge_reg_block");
		super.new(name, UVM_NO_COVERAGE);
	endfunction
	
	virtual function void build();
		
		CTRL = ctrl_reg::type_id::create("CTRL");
		CTRL.configure(this, null);
		CTRL.build();
		
		STATUS = status_reg::type_id::create("STATUS");
		STATUS.configure(this, null);
		STATUS.build();
		
		ERROR_INFO = error_info_reg::type_id::create("ERROR_INFO");
		ERROR_INFO.configure(this, null);
		ERROR_INFO.build();
		
		ERROR_ADDR = error_addr_reg::type_id::create("ERROR_ADDR");
		ERROR_ADDR.configure(this, null);
		ERROR_ADDR.build();
		
		default_map = create_map("default_map", `UVM_REG_ADDR_WIDTH'h0, 4, UVM_LITTLE_ENDIAN, 1);
		
		default_map.add_reg(CTRL, 'hF00, "RW");
		default_map.add_reg(STATUS, 'hF04, "RW");
		default_map.add_reg(ERROR_ADDR, 'hF08, "RO");
		default_map.add_reg(ERROR_INFO, 'hF0C, "RO");
		
		lock_model();
		
	endfunction
	
	

endclass