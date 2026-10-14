class bridge_reg_block extends uvm_reg_block;

	`uvm_component_utils(bridge_reg_block)
	
	function new(string name = "bridge_reg_block");
		super.new(name, UVM_NO_COVERAGE)
	endfunction
	
	virtual function void build();
		
	endfunction
	
	

endclass