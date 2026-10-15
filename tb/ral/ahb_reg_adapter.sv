class ahb_reg_adapter extends uvm_reg_adapter;
	
	`uvm_object_utils(ahb_reg_adapter)
	
	function new (string name = "ahb_reg_adapter");
		super.new(name);
	endfunction
	
	virtual function uvm_sequence_item reg2bus (const ref uvm_reg_bus_op rw);
	
	
	endfunction
	
endclass